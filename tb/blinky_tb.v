`timescale 1ns/1ps
module tb;
    localparam HALF_NS = 50;
    `include "common.vh"
    wire led;
    integer i;
    blinky #(.HALF_PERIOD(4)) dut (.clk(clk), .rst(rst), .led(led));

    initial begin
        reset();
        `CHECK(led, 1'b0)
        for (i = 1; i <= 21; i = i + 1) begin
            cycles(1);
            `CHECK(led, (i / 4) % 2)
        end
        reset();
        `CHECK(led, 1'b0)
        $display("PASS 01: LED period and reset");
        $finish;
    end
endmodule
