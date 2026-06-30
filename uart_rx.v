module uart_rx(
    input clk,
    input rst,
    input rx_line,           // serial input line
    output reg [7:0] data_out,
    output reg data_ready,    // pulses high when byte received
    output reg parity_error   // high if parity check fails
);

parameter CLKS_PER_BIT = 4;

reg [2:0] bit_index;
reg [3:0] clk_count;
reg [3:0] state;
reg [7:0] data_reg;
reg received_parity;

localparam IDLE       = 4'd0;
localparam START_BIT  = 4'd1;
localparam DATA_BITS  = 4'd2;
localparam PARITY_BIT = 4'd3;
localparam STOP_BIT   = 4'd4;

always @(posedge clk or posedge rst) begin
    if (rst) begin
        state <= IDLE;
        data_ready <= 1'b0;
        parity_error <= 1'b0;
        clk_count <= 0;
        bit_index <= 0;
    end else begin
        case(state)
            IDLE: begin
                data_ready <= 1'b0;
                if (rx_line == 1'b0) begin // detected start bit
                    state <= START_BIT;
                    clk_count <= 0;
                end
            end

            START_BIT: begin
                // sample at middle of start bit to confirm it's valid
                if (clk_count < (CLKS_PER_BIT/2)) begin
                    clk_count <= clk_count + 1;
                end else begin
                    if (rx_line == 1'b0) begin
                        clk_count <= 0;
                        state <= DATA_BITS;
                    end else begin
                        state <= IDLE; // false start bit, glitch
                    end
                end
            end

            DATA_BITS: begin
                if (clk_count < CLKS_PER_BIT-1) begin
                    clk_count <= clk_count + 1;
                end else begin
                    clk_count <= 0;
                    data_reg[bit_index] <= rx_line;
                    if (bit_index < 7) begin
                        bit_index <= bit_index + 1;
                    end else begin
                        bit_index <= 0;
                        state <= PARITY_BIT;
                    end
                end
            end

            PARITY_BIT: begin
                if (clk_count < CLKS_PER_BIT-1) begin
                    clk_count <= clk_count + 1;
                end else begin
                    clk_count <= 0;
                    received_parity <= rx_line;
                    state <= STOP_BIT;
                end
            end

            STOP_BIT: begin
                if (clk_count < CLKS_PER_BIT-1) begin
                    clk_count <= clk_count + 1;
                end else begin
                    clk_count <= 0;
                    data_out <= data_reg;
                    parity_error <= (received_parity !== (^data_reg));
                    data_ready <= 1'b1;
                    state <= IDLE;
                end
            end

            default: state <= IDLE;
        endcase
    end
end

endmodule