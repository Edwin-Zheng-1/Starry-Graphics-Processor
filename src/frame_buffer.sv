module frame_buffer (
    input  logic       clk,
	input  logic       rst,
	input  logic       clr,
	input  pixel       clr_color,
	input  logic       write,
	input  logic       read,
	input  point  	   write_address,
	input  point  	   read_address,
	input  pixel       color,
	output logic       clearing,
	output pixel 	   frame
);
	
	pixel buffer [307199:0];
	logic [18:0] clr_counter;
	
	always_ff @(posedge clk) begin
		if (rst) begin
			clearing <= 0;
		end
		else if (clr) begin
			clearing <= 1;
			clr_counter <= 0;
		end
		else if (clearing) begin
			buffer[clr_counter] <= clr_color;
			clr_counter <= clr_counter + 1;
			if (clr_counter == 307199) begin
				clr_counter <= 0;
				clearing <= 0;
			end
		end
		else if (write) begin
			buffer[write_address.y * 640 + write_address.x] <= color;
		end
		if (read) begin
			frame <= buffer[read_address.y * 640 + read_address.x];
		end
    end
	
endmodule
