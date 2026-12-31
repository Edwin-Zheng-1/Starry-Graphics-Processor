module triangle_queue (
    input  logic       clk,
	input  logic       rst,
	input  logic       write,
	input  logic       read,
	input  triangle    trig_in,
	output triangle    trig_out,
	output logic       queue_empty,
	output logic       queue_full
);
	
	triangle queue [15:0];
	
	logic [15:0] entry_taken;
	
	logic [3:0] free;
	logic [3:0] next;
	
	assign queue_empty = ~|entry_taken;
	assign queue_full = &entry_taken;
	
	
	always_ff @(posedge clk) begin
		if (rst) begin
			free <= 0;
			next <= 0;
			entry_taken <= 0;
		end
		else begin
			if (write && ~queue_full) begin
				queue[free] <= trig_in;
				entry_taken[free] <= 1;
				free <= free + 1;
			end
			if (read && ~queue_empty) begin
				trig_out <= queue[next];
				entry_taken[next] <= 0;
				next <= next + 1;
			end
		end
    end
	
endmodule