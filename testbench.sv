`timescale 1ns/1ps
module uart_tb;
  reg clk,rst;
  reg wrt_enb;
  reg [7:0] data_in;
  
  wire rdy;
  reg rdy_clr;
  wire [7:0]dout;
  
  wire busy;
  
  uart_top dut(clk,rst,wrt_enb,data_in,rdy_clr,dout,busy,rdy);
  
  
  initial begin
    clk = 0;
    rst = 1;
    wrt_enb = 0;
    data_in = 0;
    rdy_clr = 0;

    #20;
    rst = 0;
end
  
  always #10 clk = ~clk;
  
  task send_byte (input [7:0]din);
    
    begin
      @(negedge clk);
      data_in = din;
      wrt_enb = 1'b1;
      @(negedge clk)
      wrt_enb = 1'b0;
    end
  endtask
  
  task clear_ready;
    begin
      @(negedge clk);
      rdy_clr = 1'b1;
      @(negedge clk);
      rdy_clr = 1'b0;
    end
  endtask
  
task check_byte (input [7:0] expected);
  begin
    send_byte(expected);
    wait(rdy);
    if (dout === expected)
      $display("PASS: received %h", dout);
    else
      $display("FAIL: expected %h, got %h", expected, dout);
    wait(!busy);
    #10_000;
    clear_ready;
  end
endtask

initial begin
  wait(!rst);
  check_byte(8'h41);
  
  check_byte(8'h55);
  #200000;
  $finish;
end

initial begin                      
  #5_000_000;
  $display("TIMEOUT: busy=%b rdy=%b", busy, rdy);
  $finish;
end

initial begin
  $dumpfile("dump.vcd");
  $dumpvars(0,uart_tb);
end
endmodule
