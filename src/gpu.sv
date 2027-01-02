module gpu (
    input  logic       clk,
	input  logic       rst,
	input  logic       clr,
	input  pixel       clr_color,
	input  logic       write,
	input  triangle    trig_in,
	input  logic       frame_read,
	input  point       read_address,
	input  logic       tex_load,
	input  logic       [11:0] tex_load_address,
	input  pixel       tex_load_color,
	output logic       queue_empty,
	output logic       queue_full,
	output logic       busy,
	output pixel 	   frame
);
	
	logic read;
	triangle trig_out;
	
	logic depth_clearing;
	logic frame_clearing;
	point p;
	pixel color;
	logic [15:0] depth;
	logic [21:0] u;
	logic [21:0] v;
	logic [16:0] w;
	logic is_inside;
	logic valid;
	logic done;
	
	point p_store [7:0];
	logic [15:0] depth_store [7:0];
	logic [7:0] valid_store;
	
	logic [21:0] u_store [5:0];
	logic [21:0] v_store [5:0];
	
	logic [31:0] w_inv;
	logic [53:0] mul_uw;
	logic [53:0] mul_vw;
	
	logic frame_write;
	point pix_l;
	pixel pix_c;
	logic current_write;
	
	logic clear;
	logic clear_store;
	
	pixel color_null;
	
	assign busy = ~queue_empty || ~done || |valid_store || clear_store || clear || depth_clearing || current_write || frame_write || frame_clearing;
	
	always_ff @(posedge clk) begin
		if (rst) begin
			clear_store <= 0;
			clear <= 0;
		end
		if (clr) begin
			clear_store <= 1;
		end
		if (done && queue_empty && clear_store) begin
			clear <= 1;
			clear_store <= 0;
		end
		if (~clear_store) begin
			clear <= 0;
		end
	end
	
	always_ff @(posedge clk) begin
		p_store[0] <= p;
	    depth_store[0] <= depth;
		valid_store[0] <= valid && is_inside;
		
		u_store[0] <= u;
		v_store[0] <= v;
		for (int i = 1; i < 6; i++) begin
			u_store[i] <= u_store[i - 1];
			v_store[i] <= v_store[i - 1];
		end
		for (int i = 1; i < 8; i++) begin
			p_store[i] <= p_store[i - 1];
			depth_store[i] <= depth_store[i - 1];
			valid_store[i] <= valid_store[i - 1];
		end
		
		mul_uw <= u_store[5] * w_inv;
		mul_vw <= v_store[5] * w_inv;
	end
	
	triangle_queue tq (.clk(clk), .rst(rst), .write(write), .read(read), .trig_in(trig_in), .trig_out(trig_out), .queue_empty(queue_empty), .queue_full(queue_full));
	rasterizer rast (.clk(clk), .rst(rst), .queue_empty(queue_empty), .clearing(depth_clearing || frame_clearing), .read(read), .trig(trig_out), .p(p), .color(color_null), .depth_out(depth), .u_out(u), .v_out(v), .w_out(w), .is_inside(is_inside), .valid(valid), .done(done));
	reciprocal inv (.clk(clk), .x(w), .enter(valid), .reciprocal(w_inv), .return_back());
	texture_memory tmem (.clk(clk), .write(tex_load), .write_address(tex_load_address), .write_color(tex_load_color), .u(mul_uw[37:32]), .v(mul_vw[37:32]), .color(color));
	depth_buffer db (.clk(clk), .rst(rst), .clr(clear), .frame_clearing(frame_clearing), .write(valid_store[7]), .p(p_store[7]), .c(color), .d(depth_store[7]), .clearing(depth_clearing), .current_write(current_write), .done(frame_write), .pix_l(pix_l), .pix_c(pix_c));
	frame_buffer fb (.clk(clk), .rst(rst), .clr(clear), .clr_color(clr_color), .write(frame_write), .read(frame_read), .write_address(pix_l), .read_address(read_address), .color(pix_c), .clearing(frame_clearing), .frame(frame));

endmodule