typedef struct packed {
    logic [10:0] x;
    logic [9:0] y;
} point;

typedef struct packed {
    logic [7:0] r;
    logic [7:0] g;
	logic [7:0] b;
} pixel;

typedef struct packed {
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
	logic [21:0] u_start;
	logic [21:0] u_right;
	logic [21:0] u_down;
	logic [21:0] v_start;
	logic [21:0] v_right;
	logic [21:0] v_down;
} triangle;
