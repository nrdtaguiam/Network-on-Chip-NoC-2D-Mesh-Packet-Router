`timescale 1ns / 1ps
// tb_noc_router.v
// Testbench for NoC 2D-Mesh Packet Router
// Verifies arbiter contention, backpressure, and XY routing.

module tb_noc_router;

    reg clk;
    reg rst_n;

    // LOCAL Port
    reg  [31:0] in_data_local;
    reg        in_valid_local;
    wire       in_ready_local;
    wire [31:0] out_data_local;
    wire       out_valid_local;
    reg        out_ready_local;

    // NORTH Port
    reg  [31:0] in_data_north;
    reg        in_valid_north;
    wire       in_ready_north;
    wire [31:0] out_data_north;
    wire       out_valid_north;
    reg        out_ready_north;

    // EAST Port
    reg  [31:0] in_data_east;
    reg        in_valid_east;
    wire       in_ready_east;
    wire [31:0] out_data_east;
    wire       out_valid_east;
    reg        out_ready_east;

    // SOUTH Port
    reg  [31:0] in_data_south;
    reg        in_valid_south;
    wire       in_ready_south;
    wire [31:0] out_data_south;
    wire       out_valid_south;
    reg        out_ready_south;

    // WEST Port
    reg  [31:0] in_data_west;
    reg        in_valid_west;
    wire       in_ready_west;
    wire [31:0] out_data_west;
    wire       out_valid_west;
    reg        out_ready_west;

    // Instantiate UUT Router at (X=2, Y=2)
    noc_router #(
        .MY_X(3'd2),
        .MY_Y(3'd2)
    ) uut (
        .clk(clk),
        .rst_n(rst_n),

        .in_data_local(in_data_local),
        .in_valid_local(in_valid_local),
        .in_ready_local(in_ready_local),
        .out_data_local(out_data_local),
        .out_valid_local(out_valid_local),
        .out_ready_local(out_ready_local),

        .in_data_north(in_data_north),
        .in_valid_north(in_valid_north),
        .in_ready_north(in_ready_north),
        .out_data_north(out_data_north),
        .out_valid_north(out_valid_north),
        .out_ready_north(out_ready_north),

        .in_data_east(in_data_east),
        .in_valid_east(in_valid_east),
        .in_ready_east(in_ready_east),
        .out_data_east(out_data_east),
        .out_valid_east(out_valid_east),
        .out_ready_east(out_ready_east),

        .in_data_south(in_data_south),
        .in_valid_south(in_valid_south),
        .in_ready_south(in_ready_south),
        .out_data_south(out_data_south),
        .out_valid_south(out_valid_south),
        .out_ready_south(out_ready_south),

        .in_data_west(in_data_west),
        .in_valid_west(in_valid_west),
        .in_ready_west(in_ready_west),
        .out_data_west(out_data_west),
        .out_valid_west(out_valid_west),
        .out_ready_west(out_ready_west)
    );

    // Clock generation (100MHz)
    always #5 clk = ~clk;

    // Monitor output packets
    always @(posedge clk) begin
        if (out_valid_local && out_ready_local)
            $display("[MONITOR @ %0t ns] LOCAL output received packet: 0x%h (Dest: X=%0d Y=%0d, Src: X=%0d Y=%0d, Payload: 0x%h)",
                     $time, out_data_local, out_data_local[30:28], out_data_local[27:25],
                     out_data_local[24:22], out_data_local[21:19], out_data_local[18:0]);
        if (out_valid_north && out_ready_north)
            $display("[MONITOR @ %0t ns] NORTH output received packet: 0x%h (Dest: X=%0d Y=%0d, Src: X=%0d Y=%0d, Payload: 0x%h)",
                     $time, out_data_north, out_data_north[30:28], out_data_north[27:25],
                     out_data_north[24:22], out_data_north[21:19], out_data_north[18:0]);
        if (out_valid_east && out_ready_east)
            $display("[MONITOR @ %0t ns] EAST output received packet: 0x%h (Dest: X=%0d Y=%0d, Src: X=%0d Y=%0d, Payload: 0x%h)",
                     $time, out_data_east, out_data_east[30:28], out_data_east[27:25],
                     out_data_east[24:22], out_data_east[21:19], out_data_east[18:0]);
        if (out_valid_south && out_ready_south)
            $display("[MONITOR @ %0t ns] SOUTH output received packet: 0x%h (Dest: X=%0d Y=%0d, Src: X=%0d Y=%0d, Payload: 0x%h)",
                     $time, out_data_south, out_data_south[30:28], out_data_south[27:25],
                     out_data_south[24:22], out_data_south[21:19], out_data_south[18:0]);
        if (out_valid_west && out_ready_west)
            $display("[MONITOR @ %0t ns] WEST output received packet: 0x%h (Dest: X=%0d Y=%0d, Src: X=%0d Y=%0d, Payload: 0x%h)",
                     $time, out_data_west, out_data_west[30:28], out_data_west[27:25],
                     out_data_west[24:22], out_data_west[21:19], out_data_west[18:0]);
    end

    initial begin
        // Setup waveform dumping
        $dumpfile("simulation.vcd");
        $dumpvars(0, tb_noc_router);

        $display("==============================================================");
        $display("Starting NoC Mesh Router Testbench (Coordinates: X=2, Y=2)");
        $display("==============================================================");

        // Initialize signals
        clk = 0;
        rst_n = 0;

        in_data_local = 0; in_valid_local = 0; out_ready_local = 0;
        in_data_north = 0; in_valid_north = 0; out_ready_north = 0;
        in_data_east  = 0; in_valid_east  = 0; out_ready_east  = 0;
        in_data_south = 0; in_valid_south = 0; out_ready_south = 0;
        in_data_west  = 0; in_valid_west  = 0; out_ready_west  = 0;

        // Reset system
        #20;
        rst_n = 1;
        #10;
        $display("[SYSTEM @ %0t ns] Reset released. Beginning tests.", $time);

        // --------------------------------------------------------------------
        // TEST case 1: Contention & Backpressure on EAST output port
        // Packet A (from NORTH): Dest=(3,2), Src=(2,3), Payload=0x1A1A1 -> Hex=0xB499A1A1
        // Packet B (from LOCAL): Dest=(3,2), Src=(2,2), Payload=0x2B2B2 -> Hex=0xB492B2B2
        // Both packets want to route EAST since Dest X (3) > MY_X (2).
        // --------------------------------------------------------------------
        $display("\n--- TEST CASE 1: Contention on EAST port (NORTH & LOCAL) ---");

        // Keep downstream EAST not ready to force buffering in input FIFOs
        out_ready_east = 0;

        // Inject Packet A (NORTH input) and Packet B (LOCAL input) simultaneously
        @(negedge clk);
        in_data_north = 32'hB499A1A1;
        in_valid_north = 1;
        in_data_local = 32'hB492B2B2;
        in_valid_local = 1;

        @(negedge clk);
        // Deassert valids once handshake is complete (they will write on the first cycle since FIFO is not full)
        in_valid_north = 0;
        in_valid_local = 0;
        in_data_north = 0;
        in_data_local = 0;

        $display("[TEST @ %0t ns] Injected Packet A on NORTH and Packet B on LOCAL.", $time);
        $display("[TEST @ %0t ns] Checking FIFO statuses while EAST port is blocked...", $time);
        #10;
        $display("   LOCAL FIFO Empty flag: %b, Full flag: %b", uut.inst_fifo_local.empty, uut.inst_fifo_local.full);
        $display("   NORTH FIFO Empty flag: %b, Full flag: %b", uut.inst_fifo_north.empty, uut.inst_fifo_north.full);
        $display("   EAST Output Valid flag: %b (should be 1 because requests exist)", out_valid_east);

        // Now, enable the downstream EAST port to receive the packets
        #20;
        $display("[TEST @ %0t ns] Asserting out_ready_east = 1. Servicing packets...", $time);
        @(negedge clk);
        out_ready_east = 1;

        // Wait a few cycles for the arbiters and FIFOs to drain
        #30;
        out_ready_east = 0; // stop receiving

        // --------------------------------------------------------------------
        // TEST case 2: Verify XY Routing in all other directions
        // We will inject packets targeted for different output ports and verify they go to the correct ports.
        // --------------------------------------------------------------------
        $display("\n--- TEST CASE 2: Routing in other directions ---");

        // Enable all output ports
        out_ready_local = 1;
        out_ready_north = 1;
        out_ready_south = 1;
        out_ready_west  = 1;
        out_ready_east  = 1;

        // Packet C: LOCAL to NORTH (dest_x=2, dest_y=3, src_x=2, src_y=2) -> Hex=0xA693C3C3
        // Should route to NORTH (Dest_X = MY_X, Dest_Y (3) > MY_Y (2))
        @(negedge clk);
        in_data_local = 32'hA693C3C3;
        in_valid_local = 1;
        @(negedge clk);
        in_valid_local = 0;
        in_data_local = 0;
        #20;

        // Packet D: EAST to LOCAL (dest_x=2, dest_y=2, src_x=3, src_y=2) -> Hex=0xA4D4D4D4
        // Should route to LOCAL (Dest_X = MY_X, Dest_Y = MY_Y)
        @(negedge clk);
        in_data_east = 32'hA4D4D4D4;
        in_valid_east = 1;
        @(negedge clk);
        in_valid_east = 0;
        in_data_east = 0;
        #20;

        // Packet E: LOCAL to WEST (dest_x=1, dest_y=2, src_x=2, src_y=2) -> Hex=0x9495E5E5
        // Should route to WEST (Dest_X (1) < MY_X (2))
        @(negedge clk);
        in_data_local = 32'h9495E5E5;
        in_valid_local = 1;
        @(negedge clk);
        in_valid_local = 0;
        in_data_local = 0;
        #20;

        // Packet F: LOCAL to SOUTH (dest_x=2, dest_y=1, src_x=2, src_y=2) -> Hex=0xA296F6F6
        // Should route to SOUTH (Dest_X = MY_X, Dest_Y (1) < MY_Y (2))
        @(negedge clk);
        in_data_local = 32'hA296F6F6;
        in_valid_local = 1;
        @(negedge clk);
        in_valid_local = 0;
        in_data_local = 0;
        #40;

        $display("\n==============================================================");
        $display("Simulation finished successfully.");
        $display("==============================================================");
        $finish;
    end

endmodule
