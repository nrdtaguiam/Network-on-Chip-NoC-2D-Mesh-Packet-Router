`timescale 1ns / 1ps
// arbiter.v
// Synthesizable Round-Robin Arbiter for NoC Mesh Router Output Ports.
// Designed for SkyWater 130nm PDK.

module arbiter (
    input  wire       clk,
    input  wire       rst_n,
    input  wire [4:0] req,     // Requests from 5 input ports
    input  wire       update,  // Asserted when a transfer completes
    output reg  [4:0] grant    // One-hot grant to 5 input ports
);

    reg [2:0] pointer; // 0 to 4: priority pointer

    // Combinational grant logic based on current priority pointer
    always @(*) begin
        grant = 5'b0;
        case (pointer)
            3'd0: begin
                if (req[0])      grant[0] = 1'b1;
                else if (req[1]) grant[1] = 1'b1;
                else if (req[2]) grant[2] = 1'b1;
                else if (req[3]) grant[3] = 1'b1;
                else if (req[4]) grant[4] = 1'b1;
            end
            3'd1: begin
                if (req[1])      grant[1] = 1'b1;
                else if (req[2]) grant[2] = 1'b1;
                else if (req[3]) grant[3] = 1'b1;
                else if (req[4]) grant[4] = 1'b1;
                else if (req[0]) grant[0] = 1'b1;
            end
            3'd2: begin
                if (req[2])      grant[2] = 1'b1;
                else if (req[3]) grant[3] = 1'b1;
                else if (req[4]) grant[4] = 1'b1;
                else if (req[0]) grant[0] = 1'b1;
                else if (req[1]) grant[1] = 1'b1;
            end
            3'd3: begin
                if (req[3])      grant[3] = 1'b1;
                else if (req[4]) grant[4] = 1'b1;
                else if (req[0]) grant[0] = 1'b1;
                else if (req[1]) grant[1] = 1'b1;
                else if (req[2]) grant[2] = 1'b1;
            end
            3'd4: begin
                if (req[4])      grant[4] = 1'b1;
                else if (req[0]) grant[0] = 1'b1;
                else if (req[1]) grant[1] = 1'b1;
                else if (req[2]) grant[2] = 1'b1;
                else if (req[3]) grant[3] = 1'b1;
            end
            default: begin
                // Fallback to static priority if pointer is out of bounds (should not happen)
                if (req[0])      grant[0] = 1'b1;
                else if (req[1]) grant[1] = 1'b1;
                else if (req[2]) grant[2] = 1'b1;
                else if (req[3]) grant[3] = 1'b1;
                else if (req[4]) grant[4] = 1'b1;
            end
        endcase
    end

    // Sequential pointer update logic
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            pointer <= 3'd0;
        end else if (update) begin
            if (grant[0])      pointer <= 3'd1;
            else if (grant[1]) pointer <= 3'd2;
            else if (grant[2]) pointer <= 3'd3;
            else if (grant[3]) pointer <= 3'd4;
            else if (grant[4]) pointer <= 3'd0;
        end
    end

endmodule
