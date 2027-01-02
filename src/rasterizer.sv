module rasterizer (
    input  logic       clk,
	input  logic       rst,
	input  logic       queue_empty,
	input  logic       clearing,
	input  triangle    trig,
	output logic       read,
	output point       p,
	output pixel       color,
	output logic       [15:0] depth_out,
	output logic       [21:0] u_out,
	output logic       [21:0] v_out,
	output logic       [16:0] w_out,
	output logic       is_inside,
	output logic       valid,
	output logic       done
);
	
	logic fetch;
	logic wait_cycle;
	logic check;
	logic execute;
	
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
	
	logic [37:0] u_start;
	logic [37:0] u_right;
	logic [37:0] u_down;
	logic [37:0] v_start;
	logic [37:0] v_right;
	logic [37:0] v_down;
	
	logic [32:0] w_start;
	logic [32:0] w_right;
	logic [32:0] w_down;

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
	
	logic signed [31:0] depth;
	logic signed [31:0] first_depth;
	
	logic [37:0] u;
	logic [37:0] v;
	
	logic [37:0] first_u;
	logic [37:0] first_v;
	
	logic [32:0] w;
	
	logic [32:0] first_w;
	
	logic signed [11:0] a_dx;
	logic signed [11:0] a_dy;
	logic signed [11:0] b_dx;
	logic signed [11:0] b_dy;
	logic signed [11:0] c_dx;
	logic signed [11:0] c_dy;
	
	logic [10:0] min_x;
	logic [10:0] max_x;
    logic [9:0] min_y;
	logic [9:0] max_y;
	
	logic [10:0] box_min_x;
	logic [10:0] box_max_x;
    logic [9:0] box_min_y;
	logic [9:0] box_max_y;

	point p_ref;
	
	edge_test corner_correction (.a(trig.a), .b(trig.b), .p(trig.c), .dx(), .dy(), .result(correction_value));
	
	edge_test edge_1 (.a(a), .b(b), .p(p_ref), .dx(a_dx), .dy(a_dy), .result(a_value));
	edge_test edge_2 (.a(b), .b(c), .p(p_ref), .dx(b_dx), .dy(b_dy), .result(b_value));
	edge_test edge_3 (.a(c), .b(a), .p(p_ref), .dx(c_dx), .dy(c_dy), .result(c_value));

	inside_test inside_1 (.a_value(vertex_a), .b_value(vertex_b), .c_value(vertex_c), .adx(a_dx), .ady(a_dy), .bdx(b_dx), .bdy(b_dy), .cdx(c_dx), .cdy(c_dy), .is_inside(is_inside));
	
	assign color.r = red[23:16];
	assign color.g = green[23:16];
	assign color.b = blue[23:16];
	
	assign depth_out = depth[31:16];
	
	assign u_out = u[37:16];
	assign v_out = v[37:16];
	
	assign w_out = w[32:16];
	
	always_comb begin
		if (trig.a.x < trig.b.x) begin
			if (trig.a.x < trig.c.x) begin
				min_x = trig.a.x;
				if (trig.b.x < trig.c.x) begin
					max_x = trig.c.x;
				end
				else begin
					max_x = trig.b.x;
				end
			end
			else begin
				min_x = trig.c.x;
				max_x = trig.b.x;
			end
		end
		else begin
			if (trig.a.x > trig.c.x) begin
				max_x = trig.a.x;
				if (trig.b.x > trig.c.x) begin
					min_x = trig.c.x;
				end
				else begin
					min_x = trig.b.x;
				end
			end
			else begin
				min_x = trig.b.x;
				max_x = trig.c.x;
			end
		end
		
		if (trig.a.y < trig.b.y) begin
			if (trig.a.y < trig.c.y) begin
				min_y = trig.a.y;
				if (trig.b.y < trig.c.y) begin
					max_y = trig.c.y;
				end
				else begin
					max_y = trig.b.y;
				end
			end
			else begin
				min_y = trig.c.y;
				max_y = trig.b.y;
			end
		end
		else begin
			if (trig.a.y > trig.c.y) begin
				max_y = trig.a.y;
				if (trig.b.y > trig.c.y) begin
					min_y = trig.c.y;
				end
				else begin
					min_y = trig.b.y;
				end
			end
			else begin
				min_y = trig.b.y;
				max_y = trig.c.y;
			end
		end
	end
	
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
			
			u_start <= trig.u_start;
			u_right <= trig.u_right;
			u_down <= trig.u_down;
			v_start <= trig.v_start;
			v_right <= trig.v_right;
			v_down <= trig.v_down;
			
			w_start <= trig.w_start;
			w_right <= trig.w_right;
			w_down <= trig.w_down;
			
			if (correction_value < 0) begin
				a <= trig.b;
				b <= trig.a;
			end
			else begin
				a <= trig.a;
				b <= trig.b;
			end
			
			c <= trig.c;
			
			box_min_x <= min_x;
			box_min_y <= min_y;
			
			p.x <= min_x;
			p.y <= min_y;
			p_ref.x <= min_x;
			p_ref.y <= min_y;
			
			if (max_x > 639) begin
				box_max_x <= 639;
			end
			else begin
				box_max_x <= max_x;
			end
			
			if (max_y > 479) begin
				box_max_y <= 479;
			end
			else begin
				box_max_y <= max_y;
			end
			
			if ((min_x > 639) || (min_y > 479)) begin
				check <= 0;
				done <= 1;
			end
			else begin
				check <= 0;
				execute <= 1;
			end
        end
		else if (execute) begin
			
			first_vertex_a <= a_value;
			first_vertex_b <= b_value;
			first_vertex_c <= c_value;
			
			first_red <= red_start;
			first_green <= green_start;
			first_blue <= blue_start;
			
			first_depth <= depth_start;
			
			first_u <= u_start;
			first_v <= v_start;
			
			first_w <= w_start;
			
			vertex_a <= a_value;
			vertex_b <= b_value;
			vertex_c <= c_value;
			
			red <= red_start;
			green <= green_start;
			blue <= blue_start;
			
			depth <= depth_start;
			
			u <= u_start;
			v <= v_start;
			
			w <= w_start;
			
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
		else if (p.x < box_max_x) begin
			vertex_a <= vertex_a - a_dy;
			vertex_b <= vertex_b - b_dy;
			vertex_c <= vertex_c - c_dy;
			
			red <= red + red_right;
			green <= green + green_right;
			blue <= blue + blue_right;
			
			depth <= depth + depth_right;
			
			u <= u + u_right;
			v <= v + v_right;
			
			w <= w + w_right;
			
			p.x <= p.x + 1;
		end
		else if (p.y == box_max_y) begin
			p.x <= 0;
			p.y <= 0;
			
			done <= 1;
			valid <= 0;
		end
		else begin
			first_vertex_a <= first_vertex_a + a_dx;
			first_vertex_b <= first_vertex_b + b_dx;
			first_vertex_c <= first_vertex_c + c_dx;
			
			first_red <= first_red + red_down;
			first_green <= first_green + green_down;
			first_blue <= first_blue + blue_down;
			
			first_depth <= first_depth + depth_down;
			
			first_u <= first_u + u_down;
			first_v <= first_v + v_down;
			
			first_w <= first_w + w_down;
			
			vertex_a <= first_vertex_a + a_dx;
			vertex_b <= first_vertex_b + b_dx;
			vertex_c <= first_vertex_c + c_dx;
			
			red <= first_red + red_down;
			green <= first_green + green_down;
			blue <= first_blue + blue_down;
			
			depth <= first_depth + depth_down;
			
			u <= first_u + u_down;
			v <= first_v + v_down;
			
			w <= first_w + w_down;
			
			p.x <= box_min_x; 
			p.y <= p.y + 1;
		end
    end

endmodule