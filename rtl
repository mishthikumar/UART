`timescale 1ns/1ps
module baud_rate_generator#(
  parameter CLK_FREQ = 50_000_000,
  parameter BAUD = 9600 )
  (
  output tx_enb,rx_enb,
  input clk);
  
  localparam TX_DIV = CLK_FREQ / BAUD;
  localparam RX_DIV = CLK_FREQ / (BAUD*16);
  
  reg [$clog2(TX_DIV):0]tx_counter = 0;
  reg [$clog2(RX_DIV):0]rx_counter = 0;
  
  always@(posedge clk) begin
    if(tx_counter == TX_DIV-1)
      tx_counter <= 0;
    else 
      tx_counter <= tx_counter+1'b1;
  end
  always@(posedge clk)
    begin
      if(rx_counter == RX_DIV-1)
        rx_counter <= 0;
      else 
        rx_counter <= rx_counter +1'b1;
    end
  assign tx_enb = (tx_counter == TX_DIV-1);
  assign rx_enb = (rx_counter == RX_DIV-1);
 
endmodule 


module transmitter (
  input clk,rst,wr_enb,enb,
  input [7:0] data_in,
  output reg tx,
  output busy);
  
  parameter IDLE_STATE = 2'b00;
  parameter START_STATE = 2'b01;
  parameter DATA_STATE = 2'b10;
  parameter STOP_STATE= 2'b11;
  
  reg [7:0]data;
  reg [2:0]index;
  reg [1:0]state = IDLE_STATE;
  
  always@(posedge clk)
    begin
      if(rst)
        begin
          tx <= 1'b1;
          state <= IDLE_STATE;
          index <= 0;
        end
      else begin
      case(state)
        IDLE_STATE: 
          begin
            tx <= 1'b1;
            if(wr_enb)
              begin
                state <= START_STATE;
                index <= 3'b0;
                data <= data_in;
              end
            else 
              state <= IDLE_STATE;
          end
        START_STATE:
          begin
            if (enb)
              begin
                tx <= 1'b0;
                state <= DATA_STATE;
              end
            else 
              state <= START_STATE; 
          end
        DATA_STATE:
          begin
            if (enb)
              begin
                tx <= data[index];
                if(index == 7)
                  state<= STOP_STATE;
                else 
                    index <= index + 3'b1;
              end
          end
        STOP_STATE:
          begin
            if (enb)
              begin
                state <= IDLE_STATE;
                tx <= 1'b1;
              end
          end
        default:
          begin
            state <= IDLE_STATE;
          end
      endcase
     end
   end
  
  assign busy = (state != IDLE_STATE) ? 1'b1: 1'b0;
  
endmodule 


module receiver (
    input clk, rst, rdy_clr, clk_en, rx,
    output reg rdy,
    output reg [7:0] data_out
);

parameter START_STATE = 2'b00;
parameter DATA_OUT_STATE = 2'b01;
parameter STOP_STATE = 2'b10;

reg [1:0] state = START_STATE;
reg [3:0] sample = 0;
reg [2:0] index = 0;
reg [7:0] temp_reg = 0;

always @(posedge clk) begin

    if(rst) begin
        rdy <= 0;
        data_out <= 0;
        state <= START_STATE;
        sample <= 0;
        index <= 0;
        temp_reg <= 0;
    end

    else begin

        if(rdy_clr)
            rdy <= 0;

        if(clk_en) begin

            case(state)

                START_STATE: begin
                    if(!rx) begin
                        if(sample == 7) begin
                            if(!rx) begin
                                state <= DATA_OUT_STATE;
                                sample <= 0;
                                index <= 0;
                                temp_reg <= 0;
                            end
                        end
                        else
                            sample <= sample + 1'b1;
                    end
                    else
                        sample <= 0;
                end

                DATA_OUT_STATE: begin
                    if(sample == 15) begin
                        sample <= 0;
                        temp_reg[index] <= rx;

                        if(index == 7)
                            state <= STOP_STATE;
                        else
                            index <= index + 1'b1;
                    end
                    else
                        sample <= sample + 1'b1;
                end

                STOP_STATE: begin
                    if(sample == 15) begin
                        state <= START_STATE;
                        sample <= 0;
                      if(rx == 1'b1)
                        begin
                          data_out <= temp_reg;
                          rdy <= 1'b1;
                        end
                    end
                    else
                        sample <= sample + 1'b1;
                end

                default: begin
                    state <= START_STATE;
                    sample <= 0;
                end

            endcase
        end
    end
end

endmodule
  
module uart_top(
    input clk,
    input reset,
    input wr_enb,
    input [7:0] data_in,
    input rdy_clr,
    output [7:0] data_out,
    output busy,
    output rdy
);

wire tx_enb, rx_enb;
  
wire tx_temp;

baud_rate_generator baud(
    .clk(clk),
    .tx_enb(tx_enb),
    .rx_enb(rx_enb)
);

transmitter tx_unit(
    .clk(clk),
    .rst(reset),
    .wr_enb(wr_enb),
    .enb(tx_enb),
    .data_in(data_in),
  .tx(tx_temp),
    .busy(busy)
);

receiver rx_unit(
    .clk(clk),
    .rst(reset),
    .rdy_clr(rdy_clr),
    .clk_en(rx_enb),
  .rx(tx_temp),
    .rdy(rdy),
    .data_out(data_out)
);

endmodule
