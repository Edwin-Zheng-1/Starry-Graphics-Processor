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
	logic [5:0] u;
	logic [5:0] v;
	logic is_inside;
	logic valid;
	logic done;
	
	point current_pos;
	logic [15:0] current_depth;
	logic current_is_inside;
	logic current_valid;
	
	logic frame_write;
	point pix_l;
	pixel pix_c;
	logic current_write;
	
	logic clear;
	logic clear_store;
	
	pixel color_null;
	
	assign busy = ~queue_empty || ~done || (current_valid && current_is_inside) || clear_store || clear || depth_clearing || current_write || frame_write || frame_clearing;
	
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
		current_pos <= p;
		current_depth <= depth;
		current_is_inside <= is_inside;
		current_valid <= valid;
	end
	
	triangle_queue tq (.clk(clk), .rst(rst), .write(write), .read(read), .trig_in(trig_in), .trig_out(trig_out), .queue_empty(queue_empty), .queue_full(queue_full));
	rasterizer rast (.clk(clk), .rst(rst), .queue_empty(queue_empty), .clearing(depth_clearing || frame_clearing), .read(read), .trig(trig_out), .p(p), .color(color_null), .depth_out(depth), .u_out(u), .v_out(v), .is_inside(is_inside), .valid(valid), .done(done));
	texture_memory tmem (.clk(clk), .write(tex_load), .write_address(tex_load_address), .write_color(tex_load_color), .u(u), .v(v), .color(color));
	depth_buffer db (.clk(clk), .rst(rst), .clr(clear), .frame_clearing(frame_clearing), .write(current_valid && current_is_inside), .p(current_pos), .c(color), .d(current_depth), .clearing(depth_clearing), .current_write(current_write), .done(frame_write), .pix_l(pix_l), .pix_c(pix_c));
	frame_buffer fb (.clk(clk), .rst(rst), .clr(clear), .clr_color(clr_color), .write(frame_write), .read(frame_read), .write_address(pix_l), .read_address(read_address), .color(pix_c), .clearing(frame_clearing), .frame(frame));

endmodule