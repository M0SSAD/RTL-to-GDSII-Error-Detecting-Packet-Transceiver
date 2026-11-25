module tx_fsm(clk, rst_n, data_in, parity_bits, tx_start, tx_busy, tx_link_out);
input clk, rst_n;
input tx_start;
input [10:0] data_in;
input [3:0] parity_bits;
output reg tx_busy;
output reg [14:0] tx_link_out;

localparam[1:0] IDLE = 2'b00;
localparam[1:0] HDR = 2'b01;
localparam[1:0] PAYLOAD = 2'b10;

reg [1:0] state;
reg [1:0] next_state;

localparam [10:0] HEADER = 11'h7EB;
localparam [3:0] HEADER_PARITY = 4'he;

reg [10:0] data_input;
reg [3:0] input_parity;
always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        state <= IDLE;
    end else begin
        state <= next_state;
    end
end

always @(posedge clk or negedge rst_n) begin
    if(!rst_n) begin
        data_input <= 11'd0;
        input_parity <= 4'd0;
    end else if(tx_start && state == IDLE || tx_start && state == PAYLOAD) begin
        data_input <= data_in;
        input_parity <= parity_bits;
    end
end

always @(*) begin
    next_state = IDLE;
    tx_busy = 1'b0;
    tx_link_out = 15'b000_0000_0000_0000;
    case(state) 
        IDLE: begin
            tx_busy = 1'b0;
            if(tx_start) begin
                next_state = HDR;
            end
            tx_link_out = 15'b000_0000_0000_0000;
        end
        HDR: begin
            tx_link_out = {HEADER,HEADER_PARITY};
            tx_busy = 1'b1;
            next_state = PAYLOAD;
        end
        PAYLOAD: begin
            tx_link_out = {data_input,input_parity};
            if(tx_start) begin
                tx_busy = 1'b1;
                next_state = HDR;
            end else begin
                next_state = IDLE;
                tx_busy = 1'b1;
            end
        end
        default: begin
            tx_busy = 1'b0;
            next_state = IDLE;
            tx_link_out = 15'b000_0000_0000_0000;
        end
            
    endcase
end

endmodule