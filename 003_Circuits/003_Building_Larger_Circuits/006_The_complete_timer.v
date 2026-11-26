module top_module (
    input clk,
    input reset,
    input data,
    output reg [3:0] count,
    output counting,
    output done,
    input ack
);

    reg [3:0] state;
    reg [3:0] next_state;
    reg [3:0] delay;

    reg [9:0] cycle_count;

    parameter S0 = 4'd0,
              S1 = 4'd1,
              S2 = 4'd2,
              S3 = 4'd3,
              D0 = 4'd4,
              D1 = 4'd5,
              D2 = 4'd6,
              D3 = 4'd7,
              C  = 4'd8,
              W  = 4'd9;
    always @(*) begin
        case(state)

            S0: next_state = data ? S1 : S0;

            S1: next_state = data ? S2 : S0;

            S2: next_state = data ? S2 : S3;

            S3: next_state = data ? D0 : S0;

            D0: next_state = D1;

            D1: next_state = D2;

            D2: next_state = D3;

            D3: next_state = C;

            C: begin
                if(cycle_count == 10'd999 && count == 0)
                    next_state = W;
                else
                    next_state = C;
            end

            W: next_state = ack ? S0 : W;

            default: next_state = S0;

        endcase
    end
    always @(posedge clk) begin

        if(reset) begin
            state       <= S0;
            count       <= 0;
            delay       <= 0;
            cycle_count <= 0;
        end

        else begin
            state <= next_state;
            if(state == D0 || state == D1 ||
               state == D2 || state == D3) begin

                delay <= {delay[2:0], data};

            end
            if(state == D3) begin
                count <= {delay[2:0], data};
            end
         if(state == C) begin

                if(cycle_count == 10'd999) begin

                    cycle_count <= 0;

                    if(count != 0)
                        count <= count - 1;

                end

                else begin
                    cycle_count <= cycle_count + 1;
                end

            end

            else begin
                cycle_count <= 0;
            end

        end

    end

    assign counting = (state == C);
    assign done     = (state == W);

endmodule
