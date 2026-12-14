`timescale 1ns/1ps
module tb;
    localparam HALF_NS = 50, TICKS = 32;
    `include "common.vh"
    `include "serial.vh"
    wire valid, error;
    wire [7:0] data;
    integer received = 0, errors = 0;
    uart_rx #(.BIT_TICKS(TICKS)) dut (
        .clk(clk), .rst(rst), .rx(line), .data(data), .valid(valid), .error(error)
    );
    always @(posedge clk) begin
        if (valid) received <= received + 1;
        if (error) errors <= errors + 1;
    end
    initial begin
        reset();
        line = 0;
        cycles(4);
        line = 1;
        cycles(11*TICKS);
        `CHECK(received, 0)
        `CHECK(errors, 0)
        send_byte(8'h96, TICKS, 1, 0);
        `CHECK(data, 8'h96)
        send_byte(8'ha7, TICKS-1, 1, 0);
        `CHECK(data, 8'ha7)
        send_byte(0, TICKS, 1, 1);
        cycles(TICKS);
        `CHECK(received, 2)
        `CHECK(errors, 1)
        send_byte(8'hff, TICKS, 1, 0);
        `CHECK(received, 3)
        `CHECK(data, 8'hff)
        $display("PASS 04: false start, data, clock mismatch and stop error recovery");
        $finish;
    end
endmodule
