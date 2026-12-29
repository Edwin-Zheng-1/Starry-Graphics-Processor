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
    pixel apix;
	point aloc;
	pixel bpix;
    point bloc;
	pixel cpix;
	point cloc;
} triangle;
