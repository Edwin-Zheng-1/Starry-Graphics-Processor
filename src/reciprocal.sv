module reciprocal (
    input  logic       clk,
	input  logic       [16:0] x,
	input  logic       enter,
	output logic       [31:0] reciprocal,
	output logic       return_back
);
	
	logic encode;
	logic fetch;
	logic execute_1;
	logic execute_2;
	logic execute_3;
	
	logic [16:0] x_entered;
	logic [16:0] x_encoded;
	logic [16:0] x_executing;
	
	logic [16:0] guess_fetched;
	logic [16:0] guess;
	
	logic [33:0] product;
	logic [34:0] better;
	
	logic [4:0] shift_amount_fetch;
	logic [4:0] shift_amount_execute_1;
	logic [4:0] shift_amount_execute_2;
	logic [4:0] shift_amount_execute_3;
	
	reciprocal_table rt (.clk(clk), .read(fetch), .read_address(x_encoded[15:8]), .reciprocal(guess_fetched));
	
	always_ff @(posedge clk) begin
		encode <= enter;
		fetch <= encode;
		execute_1 <= fetch;
		execute_2 <= execute_1;
		execute_3 <= execute_2;
		return_back <= execute_3;
		
		x_entered <= x;
		
		if (x_entered[16]) begin
			x_encoded <= x_entered;
			shift_amount_fetch <= 0;
		end
		else if (x_entered[15]) begin
			x_encoded <= x_entered << 1;
			shift_amount_fetch <= 1;
		end
		else if (x_entered[14]) begin
			x_encoded <= x_entered << 2;
			shift_amount_fetch <= 2;
		end
		else if (x_entered[13]) begin
			x_encoded <= x_entered << 3;
			shift_amount_fetch <= 3;
		end
		else if (x_entered[12]) begin
			x_encoded <= x_entered << 4;
			shift_amount_fetch <= 4;
		end
		else if (x_entered[11]) begin
			x_encoded <= x_entered << 5;
			shift_amount_fetch <= 5;
		end
		else if (x_entered[10]) begin
			x_encoded <= x_entered << 6;
			shift_amount_fetch <= 6;
		end
		else if (x_entered[9]) begin
			x_encoded <= x_entered << 7;
			shift_amount_fetch <= 7;
		end
		else if (x_entered[8]) begin
			x_encoded <= x_entered << 8;
			shift_amount_fetch <= 8;
		end
		else if (x_entered[7]) begin
			x_encoded <= x_entered << 9;
			shift_amount_fetch <= 9;
		end
		else if (x_entered[6]) begin
			x_encoded <= x_entered << 10;
			shift_amount_fetch <= 10;
		end
		else if (x_entered[5]) begin
			x_encoded <= x_entered << 11;
			shift_amount_fetch <= 11;
		end
		else if (x_entered[4]) begin
			x_encoded <= x_entered << 12;
			shift_amount_fetch <= 12;
		end
		else if (x_entered[3]) begin
			x_encoded <= x_entered << 13;
			shift_amount_fetch <= 13;
		end
		else if (x_entered[2]) begin
			x_encoded <= x_entered << 14;
			shift_amount_fetch <= 14;
		end
		else if (x_entered[1]) begin
			x_encoded <= x_entered << 15;
			shift_amount_fetch <= 15;
		end
		else if (x_entered[0]) begin
			x_encoded <= x_entered << 16;
			shift_amount_fetch <= 16;
		end
		
		x_executing <= x_encoded;
		shift_amount_execute_1 <= shift_amount_fetch;
		
		guess <= guess_fetched;
		shift_amount_execute_2 <= shift_amount_execute_1;
		product <= x_executing * guess_fetched;
		
		shift_amount_execute_3 <= shift_amount_execute_2;
		better <= (131072 - product[32:16]) * guess;
		
		reciprocal <= better[32:16] << shift_amount_execute_3;
		
	end

endmodule