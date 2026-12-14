// Extract three consecutive channels from a zero-start-code packet.
module dmx_rx #(
    parameter integer CLK_MHZ = 12,
    parameter integer ADDRESS = 1
) (
    input wire clk, rst, dmx,
    output reg [23:0] rgb,
    output reg update
);
    localparam SEEK = 0, IN_BREAK = 1, MARK = 2, READ = 3;
    reg [1:0] state;
    reg meta, line;
    integer low_ticks, high_ticks, slot;
    reg [15:0] pending;
    wire [7:0] data;
    wire valid, error;

    always @(posedge clk) begin
        if (rst) begin
            meta <= 1;
            line <= 1;
        end else begin
            meta <= dmx;
            line <= meta;
        end
    end

    uart_rx #(.BIT_TICKS(4 * CLK_MHZ), .STOP_BITS(2)) receiver (
        .clk(clk), .rst(rst), .rx(line), .data(data),
        .valid(valid), .error(error)
    );

    always @(posedge clk) begin
        update <= 0;
        if (rst) begin
            state <= SEEK;
            low_ticks <= 0;
            high_ticks <= 0;
            slot <= 0;
            pending <= 0;
            rgb <= 0;
        end else begin
            if (line) low_ticks <= 0;
            else if (low_ticks < 88 * CLK_MHZ) low_ticks <= low_ticks + 1;

            // A new break also cancels a partial packet.
            if (!line && low_ticks >= 88 * CLK_MHZ - 1) state <= IN_BREAK;
            else case (state)
                IN_BREAK: if (line) begin
                    high_ticks <= 1;
                    state <= MARK;
                end
                MARK: if (!line) state <= SEEK;
                else if (high_ticks == 8 * CLK_MHZ - 1) begin
                    state <= READ;
                    slot <= 0;
                end else high_ticks <= high_ticks + 1;
                READ: if (error) state <= SEEK;
                else if (valid) begin
                    slot <= slot + 1;
                    if (slot == 0 && data != 0) state <= SEEK;
                    else if (slot == ADDRESS) pending[15:8] <= data;
                    else if (slot == ADDRESS + 1) pending[7:0] <= data;
                    else if (slot == ADDRESS + 2) begin
                        rgb <= {pending, data};
                        update <= 1;
                        state <= SEEK;
                    end
                end
                default: state <= SEEK;
            endcase
        end
    end
endmodule
