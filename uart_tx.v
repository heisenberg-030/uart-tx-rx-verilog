module uart_tx(
    input clk,            // system clock
    input rst,             // active high reset
    input tx_start,        // pulse high to start transmission
    input [7:0] data_in,   // byte to transmit
    output reg tx_line,    // serial output line
    output reg tx_busy     // high while transmitting
);

// Baud rate generation: assume clk = 16x baud rate for simplicity in sim
parameter CLKS_PER_BIT = 4; // small number for fast simulation

reg [2:0] bit_index;   // 0-7 for data bits, plus start/stop tracking
reg [3:0] clk_count;
reg [3:0] state;

localparam IDLE       = 4'd0;
localparam START_BIT  = 4'd1;
localparam DATA_BITS  = 4'd2;
localparam PARITY_BIT = 4'd3;
localparam STOP_BIT   = 4'd4;

reg [7:0] data_reg;
reg parity_bit;

always @(posedge clk or posedge rst) begin
    if (rst) begin
        state <= IDLE;
        tx_line <= 1'b1;  // idle line is HIGH
        tx_busy <= 1'b0;
        clk_count <= 0;
        bit_index <= 0;
    end else begin
        case(state)
            IDLE: begin
                tx_line <= 1'b1;
                tx_busy <= 1'b0;
                clk_count <= 0;
                bit_index <= 0;
                if (tx_start) begin
                    data_reg <= data_in;
                    parity_bit <= ^data_in; // XOR all bits = parity
                    state <= START_BIT;
                    tx_busy <= 1'b1;
                end
            end

            START_BIT: begin
                tx_line <= 1'b0; // start bit is LOW
                if (clk_count < CLKS_PER_BIT-1) begin
                    clk_count <= clk_count + 1;
                end else begin
                    clk_count <= 0;
                    state <= DATA_BITS;
                end
            end

            DATA_BITS: begin
                tx_line <= data_reg[bit_index];
                if (clk_count < CLKS_PER_BIT-1) begin
                    clk_count <= clk_count + 1;
                end else begin
                    clk_count <= 0;
                    if (bit_index < 7) begin
                        bit_index <= bit_index + 1;
                    end else begin
                        bit_index <= 0;
                        state <= PARITY_BIT;
                    end
                end
            end

            PARITY_BIT: begin
                tx_line <= parity_bit;
                if (clk_count < CLKS_PER_BIT-1) begin
                    clk_count <= clk_count + 1;
                end else begin
                    clk_count <= 0;
                    state <= STOP_BIT;
                end
            end

            STOP_BIT: begin
                tx_line <= 1'b1; // stop bit is HIGH
                if (clk_count < CLKS_PER_BIT-1) begin
                    clk_count <= clk_count + 1;
                end else begin
                    clk_count <= 0;
                    state <= IDLE;
                    tx_busy <= 1'b0;
                end
            end

            default: state <= IDLE;
        endcase
    end
end

endmodule