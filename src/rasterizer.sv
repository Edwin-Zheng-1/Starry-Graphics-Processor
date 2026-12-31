module rasterizer (
    input  logic       clk,
	input  logic       rst,
	input  logic       queue_empty,
	input  logic       clearing,
	input  triangle    trig,
	output logic       read,
	output point       p,
	output pixel       color,
	output logic [15:0] depth,
	output logic       is_inside,
	output logic       valid,
	output logic       done
);

	point a;
	point b;
	point c;
	logic [23:0] red_start;
	logic [23:0] red_right;
	logic [23:0] red_down;
	logic [23:0] green_start;
	logic [23:0] green_right;
	logic [23:0] green_down;
	logic [23:0] blue_start;
	logic [23:0] blue_right;
	logic [23:0] blue_down;
	logic [31:0] depth_start;
	logic [31:0] depth_right;
	logic [31:0] depth_down;
	
	logic fetch;
	logic wait_cycle;
	logic check;
	logic execute;

	point a_correct;
	point b_correct;
	point c_correct;

	logic signed [21:0] a_value;
	logic signed [21:0] b_value;
	logic signed [21:0] c_value;
	
	logic signed [21:0] correction_value;
	
	logic signed [21:0] vertex_a;
	logic signed [21:0] vertex_b;
	logic signed [21:0] vertex_c;
	
	logic signed [21:0] first_vertex_a;
	logic signed [21:0] first_vertex_b;
	logic signed [21:0] first_vertex_c;
	
	logic signed [23:0] red;
	logic signed [23:0] blue;
	logic signed [23:0] green;
	
	logic signed [23:0] first_red;
	logic signed [23:0] first_blue;
	logic signed [23:0] first_green;
	
	logic signed [31:0] current_depth;
	logic signed [31:0] first_depth;
	
	logic signed [11:0] a_dx;
	logic signed [11:0] a_dy;
	logic signed [11:0] b_dx;
	logic signed [11:0] b_dy;
	logic signed [11:0] c_dx;
	logic signed [11:0] c_dy;
	
	point p_zilch;
	
	assign p_zilch.x = 0;
	assign p_zilch.y = 0;
	
	edge_test corner_correction (.a(trig.a), .b(trig.b), .p(trig.c), .dx(), .dy(), .result(correction_value));
	
	edge_test edge_1 (.a(a_correct), .b(b_correct), .p(p_zilch), .dx(a_dx), .dy(a_dy), .result(a_value));
	edge_test edge_2 (.a(b_correct), .b(c_correct), .p(p_zilch), .dx(b_dx), .dy(b_dy), .result(b_value));
	edge_test edge_3 (.a(c_correct), .b(a_correct), .p(p_zilch), .dx(c_dx), .dy(c_dy), .result(c_value));

	inside_test inside_1 (.a_value(vertex_a), .b_value(vertex_b), .c_value(vertex_c), .adx(a_dx), .ady(a_dy), .bdx(b_dx), .bdy(b_dy), .cdx(c_dx), .cdy(c_dy), .is_inside(is_inside));
	
	assign color.r = red[23:16];
	assign color.g = green[23:16];
	assign color.b = blue[23:16];
	
	assign depth = current_depth[31:16];
	
	always_ff @(posedge clk) begin
		if (rst) begin
			p.x <= 0;
            p.y <= 0;
			
			fetch <= 0;
			wait_cycle <= 0;
			check <= 0;
			execute <= 0;
			
			read <= 0;
			
			valid <= 0;
			done <= 1;
        end
		else if (clearing) begin
		end
		else if (fetch) begin
			read <= 1;
			
			fetch <= 0;
			wait_cycle <= 1;
			
			valid <= 0;
			done <= 0;
        end
		else if (wait_cycle) begin
			read <= 0;
			wait_cycle <= 0;
			check <= 1;
        end
		else if (check) begin
			a <= trig.a;
			b <= trig.b;
			c <= trig.c;
			red_start <= trig.red_start;
			red_right <= trig.red_right;
			red_down <= trig.red_down;
			green_start <= trig.green_start;
			green_right <= trig.green_right;
			green_down <= trig.green_down;
			blue_start <= trig.blue_start;
			blue_right <= trig.blue_right;
			blue_down <= trig.blue_down;
			depth_start <= trig.depth_start;
			depth_right <= trig.depth_right;
			depth_down <= trig.depth_down;
			
			if (correction_value < 0) begin
				a_correct <= trig.b;
				b_correct <= trig.a;
			end
			else begin
				a_correct <= trig.a;
				b_correct <= trig.b;
			end
			
			c_correct <= trig.c;
			
			check <= 0;
			execute <= 1;
			
        end
		else if (execute) begin
			vertex_a <= a_value;
			vertex_b <= b_value;
			vertex_c <= c_value;
			
			red <= red_start;
			green <= green_start;
			blue <= blue_start;
			
			current_depth <= depth_start;
			
			execute <= 0;
			
			valid <= 1;
        end
		else if (done) begin
			p.x <= 0;
			p.y <= 0;
			
			if (~queue_empty) begin
				fetch <= 1;
			end
        end
		else if (p.x == 0) begin
			first_vertex_a <= vertex_a;
			first_vertex_b <= vertex_b;
			first_vertex_c <= vertex_c;
		
			vertex_a <= vertex_a - a_dy;
			vertex_b <= vertex_b - b_dy;
			vertex_c <= vertex_c - c_dy;
			
			first_red <= red;
			first_green <= green;
			first_blue <= blue;
			
			red <= red + red_right;
			green <= green + green_right;
			blue <= blue + blue_right;
			
			first_depth <= current_depth;
			
			current_depth <= current_depth + depth_right;
			
			p.x <= p.x + 1;
		end
		else if (p.x < 639) begin
			vertex_a <= vertex_a - a_dy;
			vertex_b <= vertex_b - b_dy;
			vertex_c <= vertex_c - c_dy;
			
			red <= red + red_right;
			green <= green + green_right;
			blue <= blue + blue_right;
			
			current_depth <= current_depth + depth_right;
			
			p.x <= p.x + 1;
		end
		else if (p.y == 479) begin
			p.x <= 0;
			p.y <= 0;
			
			done <= 1;
			valid <= 0;
		end
		else begin
			vertex_a <= first_vertex_a + a_dx;
			vertex_b <= first_vertex_b + b_dx;
			vertex_c <= first_vertex_c + c_dx;
			
			red <= first_red + red_down;
			green <= first_green + green_down;
			blue <= first_blue + blue_down;
			
			current_depth <= first_depth + depth_down;
			
			p.x <= 0; 
			p.y <= p.y + 1;
		end
    end

endmodule