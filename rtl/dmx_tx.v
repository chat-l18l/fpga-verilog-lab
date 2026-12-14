// Send RGB on channels 1 to 3. Fill the other slots with zero.
module dmx_tx #(
    parameter integer CLK_MHZ = 12,
    parameter integer SLOTS = 24
) (
    input wire clk, rst,
    input wire [23:0] rgb,
    output wire dmx
);
    localparam BREAK = 0, MARK = 1, SEND = 2, WAIT_END = 3;
    reg [1:0] state;
    integer tick, slot;
    reg [23:0] frame;
    reg [7:0] value;
    wire serial, busy;
    assign dmx = (state == BREAK) ? 1'b0 : serial;

    always @* begin
        case (slot)
            1: value = frame[23:16];
            2: value = frame[15:8];
            3: value = frame[7:0];
            default: value = 0; // Include the zero start code in slot 0.
        endcase
    end

    uart_tx #(.BIT_TICKS(4 * CLK_MHZ), .STOP_BITS(2)) sender (
        .clk(clk), .rst(rst), .start(state == SEND), .data(value),
        .tx(serial), .busy(busy)
    );

    always @(posedge clk) begin
        if (rst) begin
            state <= BREAK;
            tick <= 0;
            slot <= 0;
            frame <= 0;
        end else begin
            case (state)
                BREAK: if (tick == 100 * CLK_MHZ - 1) begin
                    tick <= 0;
                    state <= MARK;
                end else tick <= tick + 1;
                MARK: if (tick == 16 * CLK_MHZ - 1) begin
                    tick <= 0;
                    slot <= 0;
                    frame <= rgb; // Keep one color for the full packet.
                    state <= SEND;
                end else tick <= tick + 1;
                SEND: state <= WAIT_END;
                WAIT_END: if (!busy) begin
                    if (slot == SLOTS) state <= BREAK;
                    else begin
                        slot <= slot + 1;
                        state <= SEND;
                    end
                end
            endcase
        end
    end
endmodule
