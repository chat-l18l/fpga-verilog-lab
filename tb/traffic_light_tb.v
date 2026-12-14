`timescale 1ns/1ps
module tb;
    localparam HALF_NS = 50;
    `include "common.vh"
    wire red, green, amber;
    wire [2:0] lights = {red, green, amber};
    traffic_light #(.RED_TICKS(4), .GREEN_TICKS(3), .AMBER_TICKS(1)) dut (
        .clk(clk), .rst(rst), .red(red), .green(green), .amber(amber)
    );
    task check_state(input [2:0] expected, input integer ticks);
        repeat (ticks) begin
            `CHECK(lights, expected)
            cycles(1);
        end
    endtask

    initial begin
        reset();
        repeat (3) begin
            check_state(3'b100, 4);
            check_state(3'b010, 3);
            check_state(3'b001, 1);
        end
        cycles(5);
        `CHECK(green, 1'b1)
        reset();
        `CHECK(lights, 3'b100)
        $display("PASS 02: state order, duration and reset");
        $finish;
    end
endmodule
