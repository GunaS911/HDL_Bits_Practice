module top_module(
    input clk,
    input load,
    input [255:0] data,
    output reg [255:0] q
);

    reg [255:0] next_q;
    integer i, j;
    integer neighbors;

    always @(*) begin
        next_q = 0;

        for (i = 0; i < 16; i = i + 1) begin
            for (j = 0; j < 16; j = j + 1) begin

                neighbors = 
                    q[((i+15)%16)*16 + (j+15)%16] +
                    q[((i+15)%16)*16 + j] +
                    q[((i+15)%16)*16 + (j+1)%16] +
                    q[i*16 + (j+15)%16] +
                    q[i*16 + (j+1)%16] +
                    q[((i+1)%16)*16 + (j+15)%16] +
                    q[((i+1)%16)*16 + j] +
                    q[((i+1)%16)*16 + (j+1)%16];

                if (neighbors == 3)
                    next_q[i*16+j] = 1'b1;
                else if (neighbors == 2)
                    next_q[i*16+j] = q[i*16+j];
                else
                    next_q[i*16+j] = 1'b0;

            end
        end
    end

    always @(posedge clk) begin
        if (load)
            q <= data;
        else
            q <= next_q;
    end

endmodule
