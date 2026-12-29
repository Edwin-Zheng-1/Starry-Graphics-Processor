module edge_test (
    input  point a,
	input  point b,
	input  point p,
	output logic signed [11:0] dx,
	output logic signed [11:0] dy,
    output logic signed [21:0] result
);
	
	logic signed [11:0] px;
	logic signed [11:0] py;
	
	assign dx = b.x - a.x;
	assign dy = b.y - a.y;
	assign px = p.x - a.x;
	assign py = p.y - a.y;
	
	assign result = dx * py - dy * px;

endmodule
