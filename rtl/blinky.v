module blinky #(
    parameter integer HALF_PERIOD = 6_000_000
) (
    input wire clk, rst,
    output reg led
);
    integer count;

    always @(posedge clk) begin
        if (rst) begin
            count <= 0;
            led <= 0;
        end else if (count == HALF_PERIOD - 1) begin
            count <= 0;
            led <= !led;
        end else begin
            count <= count + 1;
        end
    end
endmodule
