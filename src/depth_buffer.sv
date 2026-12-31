module depth_buffer (
    input  logic       clk,
	input  logic       rst,
	input  logic       clr,
	input  logic       frame_clearing,
	input  logic       write,
	input  point       p,
	input  pixel       c,
	input  logic       [15:0] d,
	output logic       clearing,
	output logic       current_write,
	output logic       done,
	output point       pix_l,
	output pixel       pix_c
);
	
	logic [15:0] buffer [307199:0];
	logic [18:0] clr_counter;
	
	logic [15:0] current_depth;
	point current_p;
	pixel current_c;
	logic [15:0] current_d;
	
	point read_address;
	
	logic write_enable;
	logic [18:0] write_index;
	logic [15:0] write_data;
	
	always_comb begin
		if (clearing) begin
			write_enable = 1;
			write_index = clr_counter;
			write_data = 65535;
		end
		else if (current_write && (current_d < current_depth)) begin
			write_enable = 1;
			write_index = read_address.y * 640 + read_address.x;
			write_data = current_d;
		end
		else begin
			write_enable = 0;
			write_index = 0;
			write_data = 65535;
		end
	end
	
	always_ff @(posedge clk) begin
		if (write_enable) begin
			buffer[write_index] <= write_data;
		end
		if (write) begin
			current_depth <= buffer[p.y * 640 + p.x];
		end
	end
	
	always_ff @(posedge clk) begin
		if (rst) begin
			clearing <= 0;
			read_address.x <= 0;
			read_address.y <= 0;
			current_p <= p;
			current_c <= c;
			current_d <= d;
			current_write <= 0;
			done <= 0;
		end
		else if (clr) begin
			clearing <= 1;
			clr_counter <= 0;
			
			read_address.x <= 0;
			read_address.y <= 0;
			current_write <= 0;
			done <= 0;
		end
		else if (clearing) begin
			clr_counter <= clr_counter + 1;
			if (clr_counter == 307199) begin
				clr_counter <= 0;
				clearing <= 0;
			end
		end
		else if (frame_clearing) begin
		end
		else if (write) begin
			current_p <= p;
			current_c <= c;
			current_d <= d;
			
			read_address.x <= p.x;
			read_address.y <= p.y;
			
			current_write <= write;
		end
		else begin
			current_write <= 0;
		end
		if (current_write) begin
			if (current_d < current_depth) begin
				pix_l <= current_p;
				pix_c <= current_c;
				done <= 1;
			end
			else begin
				done <= 0;
			end
		end
		else begin
			done <= 0;
		end
    end
	
endmodule