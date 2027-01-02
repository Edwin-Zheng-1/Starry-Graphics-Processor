module alu (
	input  logic signed [31:0] a,
	input  logic signed [31:0] b,
	input         logic [3:0] op,
	output logic signed [31:0] result
);

logic signed [63:0] multiply_result;

always_comb begin
	multiply_result = 0;
	case (op)
		4'b0000: result = a + b;
		4'b0001: result = a - b;
		4'b0010: 
		begin
			multiply_result = a * b;
			result = multiply_result[47:16];
		end
		4'b0011: result = a & b;
		4'b0100: result = a ^ b;
		4'b0101: 
		begin
			if (a < b) begin
				result = 65536;
			end
			else begin
				result = 0;
			end
		end
		default: result = 0;
	endcase
end

endmodule