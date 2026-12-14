module uart_rx #(
    parameter integer BIT_TICKS = 104,
    parameter integer STOP_BITS = 1
) (
    input wire clk, rst, rx,
    output reg [7:0] data,
    output reg valid, error
);
    localparam IDLE = 0, START = 1, DATA = 2, STOP = 3, WAIT_HIGH = 4;
    reg [2:0] state;
    reg meta, sample;
    reg [7:0] shift;
    integer tick, bit_index;

    // Use two registers for the input from the other clock domain.
    always @(posedge clk) begin
        if (rst) begin
            meta <= 1;
            sample <= 1;
        end else begin
            meta <= rx;
            sample <= meta;
        end
    end

    always @(posedge clk) begin
        valid <= 0;
        error <= 0;
        if (rst) begin
            state <= IDLE;
            tick <= 0;
            bit_index <= 0;
            shift <= 0;
            data <= 0;
        end else begin
            case (state)
                IDLE: if (!sample) begin
                    tick <= BIT_TICKS / 2 - 1;
                    state <= START;
                end
                WAIT_HIGH: if (sample) state <= IDLE;
                default: if (tick > 0) begin
                    tick <= tick - 1;
                end else begin
                    // Sample each bit near its center.
                    tick <= BIT_TICKS - 1;
                    case (state)
                        START: begin
                            state <= sample ? IDLE : DATA;
                            bit_index <= 0;
                        end
                        DATA: begin
                            shift <= {sample, shift[7:1]};
                            if (bit_index == 7) begin
                                state <= STOP;
                                bit_index <= 0;
                            end else bit_index <= bit_index + 1;
                        end
                        STOP: if (!sample) begin
                            error <= 1;
                            state <= WAIT_HIGH;
                        end else if (bit_index == STOP_BITS - 1) begin
                            valid <= 1;
                            data <= shift;
                            state <= IDLE;
                        end else bit_index <= bit_index + 1;
                        default: state <= IDLE;
                    endcase
                end
            endcase
        end
    end
endmodule
