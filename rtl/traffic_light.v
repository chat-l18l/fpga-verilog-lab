module traffic_light #(
    parameter integer RED_TICKS = 48_000_000,
    parameter integer GREEN_TICKS = 36_000_000,
    parameter integer AMBER_TICKS = 12_000_000
) (
    input wire clk, rst,
    output wire red, green, amber
);
    localparam RED = 2'd0, GREEN = 2'd1, AMBER = 2'd2;
    reg [1:0] state;
    integer remaining;

    assign red = state == RED;
    assign green = state == GREEN;
    assign amber = state == AMBER;

    // Count the clock cycles left after the current cycle.
    always @(posedge clk) begin
        if (rst) begin
            state <= RED;
            remaining <= RED_TICKS - 1;
        end else if (remaining > 0) begin
            remaining <= remaining - 1;
        end else begin
            case (state)
                RED: begin
                    state <= GREEN;
                    remaining <= GREEN_TICKS - 1;
                end
                GREEN: begin
                    state <= AMBER;
                    remaining <= AMBER_TICKS - 1;
                end
                default: begin
                    state <= RED;
                    remaining <= RED_TICKS - 1;
                end
            endcase
        end
    end
endmodule
