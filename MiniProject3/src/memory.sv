//memory module for cell state storage
// 64-byte storage storing game state between game_controller and display_controller
// starts by initializing INIT_FILE (init.txt)
// operates on negedge to avoid conflicts with posedge comps, read before write to output new data
// input: clk, write_en, address (which mem to access), data_in (init or game state)
// output: data_out (new game state)

module memory #(
  parameter INIT_FILE = ""
)(
    input clk,
    input write_en,
    input [5:0] address,
    input [7:0] data_in,
    output reg [7:0] data_out
);

reg [7:0] mem [64];

initial begin
    $readmemh(INIT_FILE, mem);
end

always_ff @(negedge clk) begin
    if(write_en)
      mem[address] <= data_in;
    data_out <= mem[address];
end

endmodule