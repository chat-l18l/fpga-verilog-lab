`timescale 1ns/1ps
module tb;
    localparam HALF_NS = 500; // One cycle is one microsecond.
    `include "common.vh"
    reg [23:0] rgb = 24'h9680ff;
    wire dmx;
    dmx_tx #(.CLK_MHZ(1)) dut (.clk(clk), .rst(rst), .rgb(rgb), .dmx(dmx));

    task level(input value, input integer ticks);
        repeat (ticks) begin
            `CHECK(dmx, value)
            cycles(1);
        end
    endtask
    task check_slot(input [7:0] value);
        integer i;
        begin
            level(0, 4);
            for (i = 0; i < 8; i = i + 1) level(value[i], 4);
            level(1, 8);
        end
    endtask
    task packet(input [23:0] color);
        integer slot;
        begin
            level(0, 100);
            level(1, 17); // 16 us mark plus one cycle to start the UART.
            check_slot(0);
            rgb = 24'h112233; // This change must wait for the next packet.
            for (slot = 1; slot <= 24; slot = slot + 1) begin
                level(1, 2);
                case (slot)
                    1: check_slot(color[23:16]);
                    2: check_slot(color[15:8]);
                    3: check_slot(color[7:0]);
                    default: check_slot(0);
                endcase
            end
            level(1, 1);
            `CHECK(dmx, 1'b0)
        end
    endtask
    initial begin
        reset();
        packet(24'h9680ff);
        packet(24'h112233);
        $display("PASS 05: break, mark, 8N2, start code, 24 slots and frame snapshot");
        $finish;
    end
endmodule
