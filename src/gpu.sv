module gpu (
    input  logic       clk,
	input  logic       rst,
	input  logic       clr,
	input  pixel       clr_color,
	input  logic       write,
	input  triangle    trig_in,
	input  logic       frame_read,
	input  point       read_address,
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
	logic is_inside;
	logic valid;
	logic done;
	
	logic frame_write;
	point pix_l;
	pixel pix_c;
	logic current_write;
	
	logic clear;
	logic clear_store;
	
	assign busy = ~queue_empty || ~done || clear_store || clear || depth_clearing || current_write || frame_write || frame_clearing;
	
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
	
	triangle_queue tq (.clk(clk), .rst(rst), .write(write), .read(read), .trig_in(trig_in), .trig_out(trig_out), .queue_empty(queue_empty), .queue_full(queue_full));
	rasterizer rast (.clk(clk), .rst(rst), .queue_empty(queue_empty), .clearing(depth_clearing || frame_clearing), .read(read), .trig(trig_out), .p(p), .color(color), .depth(depth), .is_inside(is_inside), .valid(valid), .done(done));
	depth_buffer db (.clk(clk), .rst(rst), .clr(clear), .frame_clearing(frame_clearing), .write(valid && is_inside), .p(p), .c(color), .d(depth), .clearing(depth_clearing), .current_write(current_write), .done(frame_write), .pix_l(pix_l), .pix_c(pix_c));
	frame_buffer fb (.clk(clk), .rst(rst), .clr(clear), .clr_color(clr_color), .write(frame_write), .read(frame_read), .write_address(pix_l), .read_address(read_address), .color(pix_c), .clearing(frame_clearing), .frame(frame));

endmodule