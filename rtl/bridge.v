// Host command: A5 RR GG BB. Each field is one binary byte.
module bridge #(
    parameter integer CLK_MHZ = 12,
    parameter integer HOST_TICKS = (CLK_MHZ * 1_000_000 + 57600) / 115200
) (
    input wire clk, rst, host_rx,
    output wire dmx,
    output reg [23:0] rgb
);
    wire [7:0] data;
    wire valid, error;
    reg [1:0] index;
    reg [15:0] pending;
    integer gap;

    uart_rx #(.BIT_TICKS(HOST_TICKS)) host (
        .clk(clk), .rst(rst), .rx(host_rx), .data(data),
        .valid(valid), .error(error)
    );
    dmx_tx #(.CLK_MHZ(CLK_MHZ)) bus (
        .clk(clk), .rst(rst), .rgb(rgb), .dmx(dmx)
    );

    always @(posedge clk) begin
        if (rst) begin
            index <= 0;
            gap <= 0;
            pending <= 0;
            rgb <= 0;
        end else if (error || gap == 10_000 * CLK_MHZ) begin
            // Drop an incomplete command after a bad byte or a 10 ms gap.
            index <= 0;
            gap <= 0;
        end else if (valid) begin
            gap <= 0;
            case (index)
                0: if (data == 8'ha5) index <= 1;
                1: begin pending[15:8] <= data; index <= 2; end
                2: begin pending[7:0] <= data; index <= 3; end
                3: begin rgb <= {pending, data}; index <= 0; end
            endcase
        end else if (index != 0) gap <= gap + 1;
    end
endmodule
