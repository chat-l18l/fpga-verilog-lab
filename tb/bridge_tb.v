`timescale 1ns/1ps
module tb;
    localparam HALF_NS = 125, HOST_TICKS = 35; // 4 MHz / 115200, rounded.
    `include "common.vh"
    `include "serial.vh"
    wire [23:0] rgb, received;
    wire dmx, red, green, blue;
    bridge #(.CLK_MHZ(4)) dut (
        .clk(clk), .rst(rst), .host_rx(line), .dmx(dmx), .rgb(rgb)
    );
    rgb_dimmer #(.CLK_MHZ(4)) fixture (
        .clk(clk), .rst(rst), .dmx(dmx), .rgb(received),
        .red(red), .green(green), .blue(blue)
    );
    `include "pwm.vh"
    task host(input [7:0] value);
        send_byte(value, HOST_TICKS, 1, 0);
    endtask
    initial begin
        reset();
        host(8'h99); // Ignore a byte before the command.
        host(8'ha5);
        host(8'hff);
        host(8'ha5); // The marker is also a valid level.
        `CHECK(rgb, 24'h000000)
        host(0);
        `CHECK(rgb, 24'hffa500)
        cycles(7000);
        `CHECK(received, 24'hffa500)
        check_pwm(255, 165, 0);

        host(8'ha5);
        host(1);
        send_byte(2, HOST_TICKS, 1, 1);
        cycles(HOST_TICKS);
        host(3);
        host(4);
        `CHECK(rgb, 24'hffa500)
        host(8'ha5);
        host(1);
        cycles(41000);
        host(2);
        host(3);
        `CHECK(rgb, 24'hffa500)

        host(8'ha5);
        host(0);
        host(0);
        host(0);
        cycles(7000);
        `CHECK(received, 24'h000000)
        check_pwm(0, 0, 0);
        $display("PASS 06: host UART -> bridge -> DMX -> RGB PWM, timeout and blackout");
        $finish;
    end
endmodule
