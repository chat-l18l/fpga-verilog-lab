module uart_tx #(
    parameter integer BIT_TICKS = 104,
    parameter integer STOP_BITS = 1
) (
    input wire clk, rst, start,
    input wire [7:0] data,
    output wire tx,
    output reg busy
);
    reg [8:0] shift;
    integer tick, bit_index;
    assign tx = shift[0];

    always @(posedge clk) begin
        if (rst) begin
            busy <= 0;
            shift <= 9'h1ff;
            tick <= 0;
            bit_index <= 0;
        end else if (!busy) begin
            if (start) begin
                // Send the start bit first. Shift in ones for the stop bits.
                shift <= {data, 1'b0};
                busy <= 1;
                tick <= 0;
                bit_index <= 0;
            end
        end else if (tick == BIT_TICKS - 1) begin
            tick <= 0;
            shift <= {1'b1, shift[8:1]};
            if (bit_index == 8 + STOP_BITS)
                busy <= 0;
            else
                bit_index <= bit_index + 1;
        end else begin
            tick <= tick + 1;
        end
    end
endmodule
