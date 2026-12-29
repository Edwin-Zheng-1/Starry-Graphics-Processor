module inside_test (
    input  logic signed [21:0] a_value,
	input  logic signed [21:0] b_value,
	input  logic signed [21:0] c_value,
	input  logic signed [11:0] adx,
	input  logic signed [11:0] ady,
	input  logic signed [11:0] bdx,
	input  logic signed [11:0] bdy,
	input  logic signed [11:0] cdx,
	input  logic signed [11:0] cdy,
    output logic is_inside
);

	logic accept_a;
	logic accept_b;
	logic accept_c;
	
	always_comb begin
		if (a_value > 0) begin
			accept_a = 1;
		end
		else if (a_value < 0) begin
			accept_a = 0;
		end
		else begin
			if ((ady == 0) && (adx > 0)) begin
				accept_a = 1;
			end
			else if (ady < 0) begin
				accept_a = 1;
			end
			else begin
				accept_a = 0;
			end
		end
	end
	
	always_comb begin
		if (b_value > 0) begin
			accept_b = 1;
		end
		else if (b_value < 0) begin
			accept_b = 0;
		end
		else begin
			if ((bdy == 0) && (bdx > 0)) begin
				accept_b = 1;
			end
			else if (bdy < 0) begin
				accept_b = 1;
			end
			else begin
				accept_b = 0;
			end
		end
	end
	
	always_comb begin
		if (c_value > 0) begin
			accept_c = 1;
		end
		else if (c_value < 0) begin
			accept_c = 0;
		end
		else begin
			if ((cdy == 0) && (cdx > 0)) begin
				accept_c = 1;
			end
			else if (cdy < 0) begin
				accept_c = 1;
			end
			else begin
				accept_c = 0;
			end
		end
	end

	always_comb begin
		if (accept_a && accept_b && accept_c) begin
			is_inside = 1;
		end
		else begin
			is_inside = 0;
		end
	end
	
endmodule
