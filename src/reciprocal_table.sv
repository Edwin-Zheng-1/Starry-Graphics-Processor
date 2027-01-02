module reciprocal_table (
    input  logic       clk,
	input  logic       read,
	input  logic       [7:0] read_address,
	output logic       [16:0] reciprocal
);
	
	logic [16:0] rom [255:0];

	initial begin
		$readmemh("reciprocal.hex", rom);
	end

	always_ff @(posedge clk) begin
		if (read) begin
			reciprocal <= rom[read_address];
		end
	end

endmodule