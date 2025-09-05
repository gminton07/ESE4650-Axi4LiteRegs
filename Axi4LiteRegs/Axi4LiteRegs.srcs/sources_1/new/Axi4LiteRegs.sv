`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 09/04/2025 02:03:07 PM
// Design Name: 
// Module Name: Axi4LiteRegs
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////

module Axi4LiteSupporter # 
    (parameter C_S_AXI_ADDR_WIDTH = 8, C_S_AXI_DATA_WIDTH = 32)
    (
        // Simple Bus
        output logic [C_S_AXI_ADDR_WIDTH-1:0] wrAddr,
        output logic [C_S_AXI_DATA_WIDTH-1:0] wrData,
        output logic wr,
        output logic [C_S_AXI_ADDR_WIDTH-1:0] rdAddr,
        input logic [C_S_AXI_DATA_WIDTH-1:0] rdData,
        output logic rd,


        // Axi4Lite Bus
        output  logic    S_AXI_ACLK,
        output  logic    S_AXI_ARESETN,
        input logic    [C_S_AXI_ADDR_WIDTH-1:0] S_AXI_AWADDR,
        input logic    S_AXI_AWVALID,
        output  logic    S_AXI_AWREADY,
        input logic    [C_S_AXI_DATA_WIDTH-1:0] S_AXI_WDATA,
        input logic    [3:0] S_AXI_WSTRB,
        input logic    S_AXI_WVALID,
        output  logic    S_AXI_WREADY,
        input logic    [C_S_AXI_ADDR_WIDTH-1:0] S_AXI_ARADDR,
        input logic    S_AXI_ARVALID,
        output  logic    S_AXI_ARREADY,
        output  logic    [C_S_AXI_DATA_WIDTH-1:0] S_AXI_RDATA,
        output  logic    [1:0] S_AXI_RRESP,
        output  logic    S_AXI_RVALID,
        input logic    S_AXI_RREADY,
        output  logic    [1:0] S_AXI_BRESP, 
        output  logic    S_AXI_BVALID,
        input logic    S_AXI_BREADY
    );
    
    //FSM State
    typedef enum logic [3:0] {IDLE, WR1, WR2, RD1} statetype;
    statetype nextState, currState;
    
     //Write Flops
     logic [C_S_AXI_DATA_WIDTH-1:0] d_ff, q_ff;
     
     // Sequential Logic
    always_ff @ (posedge(S_AXI_ACLK)) begin
        if ( ! S_AXI_ARESETN) begin
            currState <= IDLE;
            q_ff <= 0;
        end else begin
            currState <= nextState;
            q_ff <= d_ff;
        end
    end
    
    // Combinational Logic   
    always_comb begin
        nextState = currState;
        d_ff = q_ff;
        
        S_AXI_AWREADY = 0;
        S_AXI_WREADY = 0;
        S_AXI_ARREADY = 0;
        S_AXI_RVALID = 0;
        case(currState)
            IDLE: begin
                if (S_AXI_WVALID && S_AXI_AWVALID) begin
                    nextState = WR1;
                end
                if (S_AXI_ARVALID) begin
                    nextState = RD1;
                end
            end
            WR1: begin
                S_AXI_AWREADY = 1;
                S_AXI_WREADY = 1;
                wrAddr = S_AXI_AWADDR;
                wrData = S_AXI_WDATA;
                nextState = WR2;
            end
            WR2: begin
                S_AXI_BVALID = 1;
                S_AXI_BRESP = 2'b00;
                if (S_AXI_BREADY) begin
                    nextState = IDLE;
                end
            end
            RD1: begin
                S_AXI_ARREADY = 1;
                S_AXI_RDATA = rdData;
                S_AXI_RRESP = 2'b00;
                S_AXI_RVALID = 1;
                if (S_AXI_RREADY) begin
                    nextState = IDLE;
                end
            end
                    
        endcase
    end
    
endmodule

module Registers # 
    (parameter C_S_AXI_ADDR_WIDTH = 8, C_S_AXI_DATA_WIDTH = 32)
    (
        // Simple Bus
        input logic [C_S_AXI_ADDR_WIDTH-1:0] wrAddr,
        input logic [C_S_AXI_DATA_WIDTH-1:0] wrData,
        input logic wr,
        input logic [C_S_AXI_ADDR_WIDTH-1:0] rdAddr,
        output logic [C_S_AXI_DATA_WIDTH-1:0] rdData,
        input logic rd,
        //Axi4Lite Bus
        input logic R_AXI_ACLK,
        input logic R_AXI_ARESETN
    );
   
    //FSM State     
    typedef enum logic [1:0] {IDLE, WR, RD} statetype;
    statetype nextState, currState;
    // Write Flops
    logic [C_S_AXI_DATA_WIDTH-1:0] reg0D, reg0Q;
    logic [C_S_AXI_DATA_WIDTH-1:0] reg1D, reg1Q;
    
    
    //Sequential Logic 
    always_ff @ (posedge(R_AXI_ACLK)) begin
        if (! R_AXI_ARESETN) begin
            reg0Q <= 0;
            reg1Q <= 0;
        end else begin
            reg0Q <= reg0D;
            reg1Q <= reg1D;
        end     
    end
    
    // Combinational Logic
    always_comb begin
        if (wr) begin
            if (wrAddr == 0) begin
                reg0D = wrData;
            end else if (wrAddr == 1) begin
                reg1D = wrData;
            end
        end else if (rd) begin
            if (rdAddr == 0) begin
                rdData = reg0D;
            end else if (rdAddr == 1) begin
                rdData = reg1D;
            end
        end
    end
endmodule