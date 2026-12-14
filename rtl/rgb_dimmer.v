module rgb_dimmer #(
    parameter integer CLK_MHZ = 12,
    parameter integer ADDRESS = 1
) (
    input wire clk, rst, dmx,
    output wire red, green, blue,
    output wire [23:0] rgb
);
    wire update;
    reg [7:0] phase;
    reg [23:0] levels;
    reg [23:0] next_levels;

    dmx_rx #(.CLK_MHZ(CLK_MHZ), .ADDRESS(ADDRESS)) input_bus (
        .clk(clk), .rst(rst), .dmx(dmx), .rgb(rgb), .update(update)
    );

    // Use 255 steps. Level 0 is always off. Level 255 is always on.
    always @(posedge clk) begin
        if (rst) begin
            phase <= 0;
            levels <= 0;
            next_levels <= 0;
        end else begin
            if (update) next_levels <= rgb;
            if (phase == 254) begin
                levels <= next_levels;
                phase <= 0;
            end else phase <= phase + 1'b1;
        end
    end
    assign red = phase < levels[23:16];
    assign green = phase < levels[15:8];
    assign blue = phase < levels[7:0];
endmodule
