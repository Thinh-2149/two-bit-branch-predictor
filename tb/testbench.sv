`timescale 1ns/1ps
module testbench;
  logic clk=0, reset=1;
  logic update=1,taken=1; logic [3:0] word_address=1; wire prediction; wire [1:0] state;
  two_bit_branch_predictor dut(.*);
  task tick;
    begin #2; clk=1; #2; clk=0; #2; end
  endtask
  initial begin
    $dumpfile("build/trace.vcd");
    $dumpvars(0,testbench);
    tick;
    reset=0;
    tick; if(state!=2) $fatal; $display("ROW 1 1 %02b %b",state,prediction);
tick; if(state!=3) $fatal; $display("ROW 1 1 %02b %b",state,prediction);
word_address=5;taken=0;tick; if(state!=2) $fatal; $display("ROW 5 0 %02b %b",state,prediction);
tick; if(state!=1) $fatal; $display("ROW 5 0 %02b %b",state,prediction);
    word_address=2;taken=1;repeat(6) tick;if(state!==3) $fatal(1,"Upper saturation");
taken=0;tick;if(state!==2 || prediction!==1) $fatal(1,"Strong prediction changed too soon");
repeat(6) tick;if(state!==0 || prediction!==0) $fatal(1,"Lower saturation");
    $display("CHECK_OK");
    $finish;
  end
endmodule
