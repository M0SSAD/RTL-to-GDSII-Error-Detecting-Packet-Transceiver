`default_nettype none

module rx_fsm(
    input wire clk,
    input wire rst_n,
    input wire [14: 0] rx_link_in,
    input wire [3:0] input_s,
    output reg [10:0] rx_data,
    output reg rx_valid,
    output reg rx_error
);
    reg [1: 0] cs, ns;
    reg[3: 0] S;
    reg[14: 0] data_in;

    // Gray-encoded states.
    localparam MONITORING = 2'b00;
    localparam DISCARDED = 2'b01; // If a received packet header is corrupted, skip the payload.
    localparam PAYLOAD = 2'b11;

    always @(posedge clk or negedge rst_n) begin // Async reset.
        if(!rst_n) begin
            cs <= MONITORING;
            S <= 'b0;
            data_in <= 'b0;
        end
        else begin 
            cs <= ns;
            S <= input_s;
            data_in <= rx_link_in;
        end
    end

    always@(*) begin
        ns = MONITORING;
        rx_data = 'b0;
        rx_valid = 'b0;
        rx_error = 'b0;

        case(cs)
            MONITORING: begin
                if(data_in == 'b0) begin
                    rx_valid = 'b0;
                    rx_error = 'b0;
                end
                else begin
                    if(data_in[14:4] == 11'h7EB && S == 'b0) begin
                        rx_valid = 'b1;
                        rx_error = 'b0;
                        ns = PAYLOAD;
                    end
                    else begin
                        rx_valid = 'b0;
                        rx_error = 'b1;
                        ns = DISCARDED;
                    end
                end
            end
            DISCARDED: begin
                ns = MONITORING;
            end
            PAYLOAD: begin
                if(S == 'b0) begin
                    rx_valid = 'b1;
                    rx_error = 'b0;
                    rx_data = data_in[14:4];
                    ns = MONITORING;
                end
                else begin
                    rx_valid = 'b0;
                    rx_error = 'b1;
                    rx_data = data_in[14:4];
                    ns = MONITORING;
                end
            end
            default: begin
                ns = MONITORING;
            end
        endcase
    end
endmodule

`default_nettype none
