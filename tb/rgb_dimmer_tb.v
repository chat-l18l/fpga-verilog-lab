`timescale 1ns/1ps
module tb;
    localparam HALF_NS = 250, TICKS = 8; // 2 MHz clock.
    `include "common.vh"
    `include "serial.vh"
    wire red, green, blue;
    wire [23:0] rgb;
    rgb_dimmer #(.CLK_MHZ(2), .ADDRESS(2)) dut (
        .clk(clk), .rst(rst), .dmx(line), .rgb(rgb),
        .red(red), .green(green), .blue(blue)
    );
    `include "pwm.vh"
    task slot(input [7:0] value);
        send_byte(value, TICKS, 2, 0);
    endtask
    task header(input integer low_us, high_us, input [7:0] code);
        begin
            line = 0;
            cycles(2 * low_us);
            line = 1;
            cycles(2 * high_us);
            slot(code);
            slot(8'h69); // Channel 1 belongs to a different device.
        end
    endtask
    task color;
        begin
            slot(0);
            slot(128);
            slot(255);
            cycles(10);
        end
    endtask
    initial begin
        reset();
        check_pwm(0, 0, 0);
        header(80, 16, 0);
        color();
        `CHECK(rgb, 24'h000000)
        header(100, 6, 0);
        color();
        `CHECK(rgb, 24'h000000)
        header(100, 16, 1);
        color();
        `CHECK(rgb, 24'h000000)
        header(100, 16, 0);
        slot(0);
        send_byte(128, TICKS, 2, 2);
        slot(255);
        slot(255);
        cycles(10);
        `CHECK(rgb, 24'h000000)
        header(88, 8, 0);
        color();
        `CHECK(rgb, 24'h0080ff)
        check_pwm(0, 128, 255);
        header(100, 16, 0);
        slot(42);
        slot(42);
        cycles(100);
        `CHECK(rgb, 24'h0080ff)
        $display("PASS 07: break and mark limits, address, error rejection and PWM levels");
        $finish;
    end
endmodule
