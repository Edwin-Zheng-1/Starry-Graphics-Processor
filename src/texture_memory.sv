module texture_memory (
    input  logic       clk,
	input  logic       write,
	input  logic       [11:0] write_address,
	input  pixel       write_color,
	input  logic       [5:0] u,
	input  logic       [5:0] v,
	output pixel       color
);
	
	pixel memory [4095:0];
	
	always_ff @(posedge clk) begin
		if (write) begin
			memory[write_address] <= write_color;
		end
		color <= memory[{v,u}];
	end
	
endmodule