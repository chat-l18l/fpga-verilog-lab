`timescale 1ns/1ps
module tb;
    localparam HALF_NS = 50, TICKS = 8;
    `include "common.vh"
    reg start = 0;
    reg [7:0] data;
    wire tx, busy;
    uart_tx #(.BIT_TICKS(TICKS)) dut (
        .clk(clk), .rst(rst), .start(start), .data(data), .tx(tx), .busy(busy)
    );

    task check_byte(input [7:0] value);
        integer i;
        reg [9:0] bits;
        begin
            bits = {1'b1, value, 1'b0};
            data = value;
            start = 1;
            cycles(1);
            start = 0;
            data = ~value;
            for (i = 0; i < 10 * TICKS; i = i + 1) begin
                `CHECK(tx, bits[i / TICKS])
                `CHECK(busy, 1'b1)
                start = (i == 13); // The sender must ignore this request.
                cycles(1);
            end
            `CHECK(busy, 1'b0)
            `CHECK(tx, 1'b1)
        end
    endtask
    initial begin
        reset();
        `CHECK(tx, 1'b1)
        check_byte(8'h96);
        check_byte(0);
        check_byte(255);
        $display("PASS 03: 8N1, bit order, bit time and busy");
        $finish;
    end
endmodule
