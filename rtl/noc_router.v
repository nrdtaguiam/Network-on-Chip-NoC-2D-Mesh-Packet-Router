`timescale 1ns / 1ps
// noc_router.v
// Top-Level Network-on-Chip (NoC) 2D-Mesh Packet Router Module.
// Designed for SkyWater 130nm PDK.

module noc_router #(
    parameter [2:0] MY_X = 3'd0,
    parameter [2:0] MY_Y = 3'd0
)(
    input wire clk,
    input wire rst_n,

    // LOCAL Port
    input  wire [31:0] in_data_local,
    input  wire        in_valid_local,
    output wire        in_ready_local,
    output reg  [31:0] out_data_local,
    output wire        out_valid_local,
    input  wire        out_ready_local,

    // NORTH Port
    input  wire [31:0] in_data_north,
    input  wire        in_valid_north,
    output wire        in_ready_north,
    output reg  [31:0] out_data_north,
    output wire        out_valid_north,
    input  wire        out_ready_north,

    // EAST Port
    input  wire [31:0] in_data_east,
    input  wire        in_valid_east,
    output wire        in_ready_east,
    output reg  [31:0] out_data_east,
    output wire        out_valid_east,
    input  wire        out_ready_east,

    // SOUTH Port
    input  wire [31:0] in_data_south,
    input  wire        in_valid_south,
    output wire        in_ready_south,
    output reg  [31:0] out_data_south,
    output wire        out_valid_south,
    input  wire        out_ready_south,

    // WEST Port
    input  wire [31:0] in_data_west,
    input  wire        in_valid_west,
    output wire        in_ready_west,
    output reg  [31:0] out_data_west,
    output wire        out_valid_west,
    input  wire        out_ready_west
);

    // Port indices mapping
    localparam PORT_LOCAL = 0;
    localparam PORT_NORTH = 1;
    localparam PORT_EAST  = 2;
    localparam PORT_SOUTH = 3;
    localparam PORT_WEST  = 4;

    // FIFO Interface Wires
    wire [31:0] fifo_dout  [0:4];
    wire        fifo_empty [0:4];
    wire        fifo_full  [0:4];
    wire        fifo_valid [0:4];
    wire [4:0]  fifo_wr_en;
    wire [4:0]  fifo_rd_en;

    // Assign FIFO write enables based on handshakes
    assign in_ready_local = !fifo_full[PORT_LOCAL];
    assign in_ready_north = !fifo_full[PORT_NORTH];
    assign in_ready_east  = !fifo_full[PORT_EAST];
    assign in_ready_south = !fifo_full[PORT_SOUTH];
    assign in_ready_west  = !fifo_full[PORT_WEST];

    assign fifo_wr_en[PORT_LOCAL] = in_valid_local && in_ready_local;
    assign fifo_wr_en[PORT_NORTH] = in_valid_north && in_ready_north;
    assign fifo_wr_en[PORT_EAST]  = in_valid_east  && in_ready_east;
    assign fifo_wr_en[PORT_SOUTH] = in_valid_south && in_ready_south;
    assign fifo_wr_en[PORT_WEST]  = in_valid_west  && in_ready_west;

    assign fifo_valid[PORT_LOCAL] = !fifo_empty[PORT_LOCAL];
    assign fifo_valid[PORT_NORTH] = !fifo_empty[PORT_NORTH];
    assign fifo_valid[PORT_EAST]  = !fifo_empty[PORT_EAST];
    assign fifo_valid[PORT_SOUTH] = !fifo_empty[PORT_SOUTH];
    assign fifo_valid[PORT_WEST]  = !fifo_empty[PORT_WEST];

    // Instantiate 5 FIFO Buffers (one for each input port)
    fifo_buffer #(.DATA_WIDTH(32), .DEPTH(4)) inst_fifo_local (
        .clk(clk),
        .rst_n(rst_n),
        .wr_en(fifo_wr_en[PORT_LOCAL]),
        .rd_en(fifo_rd_en[PORT_LOCAL]),
        .din(in_data_local),
        .dout(fifo_dout[PORT_LOCAL]),
        .full(fifo_full[PORT_LOCAL]),
        .empty(fifo_empty[PORT_LOCAL])
    );

    fifo_buffer #(.DATA_WIDTH(32), .DEPTH(4)) inst_fifo_north (
        .clk(clk),
        .rst_n(rst_n),
        .wr_en(fifo_wr_en[PORT_NORTH]),
        .rd_en(fifo_rd_en[PORT_NORTH]),
        .din(in_data_north),
        .dout(fifo_dout[PORT_NORTH]),
        .full(fifo_full[PORT_NORTH]),
        .empty(fifo_empty[PORT_NORTH])
    );

    fifo_buffer #(.DATA_WIDTH(32), .DEPTH(4)) inst_fifo_east (
        .clk(clk),
        .rst_n(rst_n),
        .wr_en(fifo_wr_en[PORT_EAST]),
        .rd_en(fifo_rd_en[PORT_EAST]),
        .din(in_data_east),
        .dout(fifo_dout[PORT_EAST]),
        .full(fifo_full[PORT_EAST]),
        .empty(fifo_empty[PORT_EAST])
    );

    fifo_buffer #(.DATA_WIDTH(32), .DEPTH(4)) inst_fifo_south (
        .clk(clk),
        .rst_n(rst_n),
        .wr_en(fifo_wr_en[PORT_SOUTH]),
        .rd_en(fifo_rd_en[PORT_SOUTH]),
        .din(in_data_south),
        .dout(fifo_dout[PORT_SOUTH]),
        .full(fifo_full[PORT_SOUTH]),
        .empty(fifo_empty[PORT_SOUTH])
    );

    fifo_buffer #(.DATA_WIDTH(32), .DEPTH(4)) inst_fifo_west (
        .clk(clk),
        .rst_n(rst_n),
        .wr_en(fifo_wr_en[PORT_WEST]),
        .rd_en(fifo_rd_en[PORT_WEST]),
        .din(in_data_west),
        .dout(fifo_dout[PORT_WEST]),
        .full(fifo_full[PORT_WEST]),
        .empty(fifo_empty[PORT_WEST])
    );

    // XY Routing Combinational Logic for each input port
    // Extract destinations
    wire [2:0] dest_x_local = fifo_dout[PORT_LOCAL][30:28];
    wire [2:0] dest_y_local = fifo_dout[PORT_LOCAL][27:25];

    wire [2:0] dest_x_north = fifo_dout[PORT_NORTH][30:28];
    wire [2:0] dest_y_north = fifo_dout[PORT_NORTH][27:25];

    wire [2:0] dest_x_east  = fifo_dout[PORT_EAST][30:28];
    wire [2:0] dest_y_east  = fifo_dout[PORT_EAST][27:25];

    wire [2:0] dest_x_south = fifo_dout[PORT_SOUTH][30:28];
    wire [2:0] dest_y_south = fifo_dout[PORT_SOUTH][27:25];

    wire [2:0] dest_x_west  = fifo_dout[PORT_WEST][30:28];
    wire [2:0] dest_y_west  = fifo_dout[PORT_WEST][27:25];

    // Request lines from each input port to each output port
    // Each is a 5-bit vector where bit j is high if input p requests output j.
    reg [4:0] req_dir_local;
    reg [4:0] req_dir_north;
    reg [4:0] req_dir_east;
    reg [4:0] req_dir_south;
    reg [4:0] req_dir_west;

    // XY Routing for LOCAL Input FIFO
    always @(*) begin
        req_dir_local = 5'b0;
        if (fifo_valid[PORT_LOCAL] && fifo_dout[PORT_LOCAL][31]) begin
            if (dest_x_local > MY_X) begin
                req_dir_local[PORT_EAST] = 1'b1;
            end else if (dest_x_local < MY_X) begin
                req_dir_local[PORT_WEST] = 1'b1;
            end else begin // dest_x == MY_X
                if (dest_y_local > MY_Y) begin
                    req_dir_local[PORT_NORTH] = 1'b1;
                end else if (dest_y_local < MY_Y) begin
                    req_dir_local[PORT_SOUTH] = 1'b1;
                end else begin
                    req_dir_local[PORT_LOCAL] = 1'b1;
                end
            end
        end
    end

    // XY Routing for NORTH Input FIFO
    always @(*) begin
        req_dir_north = 5'b0;
        if (fifo_valid[PORT_NORTH] && fifo_dout[PORT_NORTH][31]) begin
            if (dest_x_north > MY_X) begin
                req_dir_north[PORT_EAST] = 1'b1;
            end else if (dest_x_north < MY_X) begin
                req_dir_north[PORT_WEST] = 1'b1;
            end else begin
                if (dest_y_north > MY_Y) begin
                    req_dir_north[PORT_NORTH] = 1'b1;
                end else if (dest_y_north < MY_Y) begin
                    req_dir_north[PORT_SOUTH] = 1'b1;
                end else begin
                    req_dir_north[PORT_LOCAL] = 1'b1;
                end
            end
        end
    end

    // XY Routing for EAST Input FIFO
    always @(*) begin
        req_dir_east = 5'b0;
        if (fifo_valid[PORT_EAST] && fifo_dout[PORT_EAST][31]) begin
            if (dest_x_east > MY_X) begin
                req_dir_east[PORT_EAST] = 1'b1;
            end else if (dest_x_east < MY_X) begin
                req_dir_east[PORT_WEST] = 1'b1;
            end else begin
                if (dest_y_east > MY_Y) begin
                    req_dir_east[PORT_NORTH] = 1'b1;
                end else if (dest_y_east < MY_Y) begin
                    req_dir_east[PORT_SOUTH] = 1'b1;
                end else begin
                    req_dir_east[PORT_LOCAL] = 1'b1;
                end
            end
        end
    end

    // XY Routing for SOUTH Input FIFO
    always @(*) begin
        req_dir_south = 5'b0;
        if (fifo_valid[PORT_SOUTH] && fifo_dout[PORT_SOUTH][31]) begin
            if (dest_x_south > MY_X) begin
                req_dir_south[PORT_EAST] = 1'b1;
            end else if (dest_x_south < MY_X) begin
                req_dir_south[PORT_WEST] = 1'b1;
            end else begin
                if (dest_y_south > MY_Y) begin
                    req_dir_south[PORT_NORTH] = 1'b1;
                end else if (dest_y_south < MY_Y) begin
                    req_dir_south[PORT_SOUTH] = 1'b1;
                end else begin
                    req_dir_south[PORT_LOCAL] = 1'b1;
                end
            end
        end
    end

    // XY Routing for WEST Input FIFO
    always @(*) begin
        req_dir_west = 5'b0;
        if (fifo_valid[PORT_WEST] && fifo_dout[PORT_WEST][31]) begin
            if (dest_x_west > MY_X) begin
                req_dir_west[PORT_EAST] = 1'b1;
            end else if (dest_x_west < MY_X) begin
                req_dir_west[PORT_WEST] = 1'b1;
            end else begin
                if (dest_y_west > MY_Y) begin
                    req_dir_west[PORT_NORTH] = 1'b1;
                end else if (dest_y_west < MY_Y) begin
                    req_dir_west[PORT_SOUTH] = 1'b1;
                end else begin
                    req_dir_west[PORT_LOCAL] = 1'b1;
                end
            end
        end
    end

    // Request vectors for each output port arbiter
    // req_to_out_j[i] is high if input i wants to go to output j.
    wire [4:0] req_to_out_local;
    wire [4:0] req_to_out_north;
    wire [4:0] req_to_out_east;
    wire [4:0] req_to_out_south;
    wire [4:0] req_to_out_west;

    assign req_to_out_local = {req_dir_west[PORT_LOCAL], req_dir_south[PORT_LOCAL], req_dir_east[PORT_LOCAL], req_dir_north[PORT_LOCAL], req_dir_local[PORT_LOCAL]};
    assign req_to_out_north = {req_dir_west[PORT_NORTH], req_dir_south[PORT_NORTH], req_dir_east[PORT_NORTH], req_dir_north[PORT_NORTH], req_dir_local[PORT_NORTH]};
    assign req_to_out_east  = {req_dir_west[PORT_EAST],  req_dir_south[PORT_EAST],  req_dir_east[PORT_EAST],  req_dir_north[PORT_EAST],  req_dir_local[PORT_EAST]};
    assign req_to_out_south = {req_dir_west[PORT_SOUTH], req_dir_south[PORT_SOUTH], req_dir_east[PORT_SOUTH], req_dir_north[PORT_SOUTH], req_dir_local[PORT_SOUTH]};
    assign req_to_out_west  = {req_dir_west[PORT_WEST],  req_dir_south[PORT_WEST],  req_dir_east[PORT_WEST],  req_dir_north[PORT_WEST],  req_dir_local[PORT_WEST]};

    // Instantiate Round-Robin Arbiters for each output port
    wire [4:0] grant_local;
    wire [4:0] grant_north;
    wire [4:0] grant_east;
    wire [4:0] grant_south;
    wire [4:0] grant_west;

    arbiter inst_arbiter_local (
        .clk(clk),
        .rst_n(rst_n),
        .req(req_to_out_local),
        .update(out_valid_local && out_ready_local),
        .grant(grant_local)
    );

    arbiter inst_arbiter_north (
        .clk(clk),
        .rst_n(rst_n),
        .req(req_to_out_north),
        .update(out_valid_north && out_ready_north),
        .grant(grant_north)
    );

    arbiter inst_arbiter_east (
        .clk(clk),
        .rst_n(rst_n),
        .req(req_to_out_east),
        .update(out_valid_east && out_ready_east),
        .grant(grant_east)
    );

    arbiter inst_arbiter_south (
        .clk(clk),
        .rst_n(rst_n),
        .req(req_to_out_south),
        .update(out_valid_south && out_ready_south),
        .grant(grant_south)
    );

    arbiter inst_arbiter_west (
        .clk(clk),
        .rst_n(rst_n),
        .req(req_to_out_west),
        .update(out_valid_west && out_ready_west),
        .grant(grant_west)
    );

    // Output valid assignment (valid if any request was granted by the arbiter)
    assign out_valid_local = |grant_local;
    assign out_valid_north = |grant_north;
    assign out_valid_east  = |grant_east;
    assign out_valid_south = |grant_south;
    assign out_valid_west  = |grant_west;

    // Output data multiplexing based on grants
    always @(*) begin
        out_data_local = 32'b0;
        if (grant_local[PORT_LOCAL])      out_data_local = fifo_dout[PORT_LOCAL];
        else if (grant_local[PORT_NORTH]) out_data_local = fifo_dout[PORT_NORTH];
        else if (grant_local[PORT_EAST])  out_data_local = fifo_dout[PORT_EAST];
        else if (grant_local[PORT_SOUTH]) out_data_local = fifo_dout[PORT_SOUTH];
        else if (grant_local[PORT_WEST])  out_data_local = fifo_dout[PORT_WEST];
    end

    always @(*) begin
        out_data_north = 32'b0;
        if (grant_north[PORT_LOCAL])      out_data_north = fifo_dout[PORT_LOCAL];
        else if (grant_north[PORT_NORTH]) out_data_north = fifo_dout[PORT_NORTH];
        else if (grant_north[PORT_EAST])  out_data_north = fifo_dout[PORT_EAST];
        else if (grant_north[PORT_SOUTH]) out_data_north = fifo_dout[PORT_SOUTH];
        else if (grant_north[PORT_WEST])  out_data_north = fifo_dout[PORT_WEST];
    end

    always @(*) begin
        out_data_east = 32'b0;
        if (grant_east[PORT_LOCAL])      out_data_east = fifo_dout[PORT_LOCAL];
        else if (grant_east[PORT_NORTH]) out_data_east = fifo_dout[PORT_NORTH];
        else if (grant_east[PORT_EAST])  out_data_east = fifo_dout[PORT_EAST];
        else if (grant_east[PORT_SOUTH]) out_data_east = fifo_dout[PORT_SOUTH];
        else if (grant_east[PORT_WEST])  out_data_east = fifo_dout[PORT_WEST];
    end

    always @(*) begin
        out_data_south = 32'b0;
        if (grant_south[PORT_LOCAL])      out_data_south = fifo_dout[PORT_LOCAL];
        else if (grant_south[PORT_NORTH]) out_data_south = fifo_dout[PORT_NORTH];
        else if (grant_south[PORT_EAST])  out_data_south = fifo_dout[PORT_EAST];
        else if (grant_south[PORT_SOUTH]) out_data_south = fifo_dout[PORT_SOUTH];
        else if (grant_south[PORT_WEST])  out_data_south = fifo_dout[PORT_WEST];
    end

    always @(*) begin
        out_data_west = 32'b0;
        if (grant_west[PORT_LOCAL])      out_data_west = fifo_dout[PORT_LOCAL];
        else if (grant_west[PORT_NORTH]) out_data_west = fifo_dout[PORT_NORTH];
        else if (grant_west[PORT_EAST])  out_data_west = fifo_dout[PORT_EAST];
        else if (grant_west[PORT_SOUTH]) out_data_west = fifo_dout[PORT_SOUTH];
        else if (grant_west[PORT_WEST])  out_data_west = fifo_dout[PORT_WEST];
    end

    // FIFO Read Enables
    // An input FIFO is popped if it is granted by any output arbiter AND that output is ready
    assign fifo_rd_en[PORT_LOCAL] = (grant_local[PORT_LOCAL] && out_ready_local) ||
                                    (grant_north[PORT_LOCAL] && out_ready_north) ||
                                    (grant_east[PORT_LOCAL]  && out_ready_east)  ||
                                    (grant_south[PORT_LOCAL] && out_ready_south) ||
                                    (grant_west[PORT_LOCAL]  && out_ready_west);

    assign fifo_rd_en[PORT_NORTH] = (grant_local[PORT_NORTH] && out_ready_local) ||
                                    (grant_north[PORT_NORTH] && out_ready_north) ||
                                    (grant_east[PORT_NORTH]  && out_ready_east)  ||
                                    (grant_south[PORT_NORTH] && out_ready_south) ||
                                    (grant_west[PORT_NORTH]  && out_ready_west);

    assign fifo_rd_en[PORT_EAST]  = (grant_local[PORT_EAST]  && out_ready_local) ||
                                    (grant_north[PORT_EAST]  && out_ready_north) ||
                                    (grant_east[PORT_EAST]   && out_ready_east)  ||
                                    (grant_south[PORT_EAST]  && out_ready_south) ||
                                    (grant_west[PORT_EAST]   && out_ready_west);

    assign fifo_rd_en[PORT_SOUTH] = (grant_local[PORT_SOUTH] && out_ready_local) ||
                                    (grant_north[PORT_SOUTH] && out_ready_north) ||
                                    (grant_east[PORT_SOUTH]  && out_ready_east)  ||
                                    (grant_south[PORT_SOUTH] && out_ready_south) ||
                                    (grant_west[PORT_SOUTH]  && out_ready_west);

    assign fifo_rd_en[PORT_WEST]  = (grant_local[PORT_WEST]  && out_ready_local) ||
                                    (grant_north[PORT_WEST]  && out_ready_north) ||
                                    (grant_east[PORT_WEST]   && out_ready_east)  ||
                                    (grant_south[PORT_WEST]  && out_ready_south) ||
                                    (grant_west[PORT_WEST]   && out_ready_west);

endmodule
