module two_bit_branch_predictor(
  input logic clk, reset, update, taken,
  input logic [3:0] word_address, output logic prediction,
  output logic [1:0] state
);
  logic [1:0] table_entries [0:3];
  wire [1:0] index = word_address[1:0];
  assign state=table_entries[index];
  assign prediction=state[1];
  always_ff @(posedge clk) begin
    if(reset) begin for(integer i=0;i<4;i++) table_entries[i]<=1; end
    else if(update && taken && state!=3) table_entries[index]<=state+1;
    else if(update && !taken && state!=0) table_entries[index]<=state-1;
  end
endmodule
