`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 08/28/2025 03:09:59 PM
// Design Name: 
// Module Name: Axi4LiteManager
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

module Axi4LiteManager # 
    (parameter C_M_AXI_ADDR_WIDTH = 8, C_M_AXI_DATA_WIDTH = 32)
    (
        // Simple Bus
        input  logic    [C_M_AXI_ADDR_WIDTH-1:0] wrAddr,
        input  logic    [C_M_AXI_DATA_WIDTH-1:0] wrData,
        input  logic    wr,
        output  logic   wrDone,
        input  logic    [C_M_AXI_ADDR_WIDTH-1:0] rdAddr,
        output logic    [C_M_AXI_DATA_WIDTH-1:0] rdData,
        input  logic    rd,
        output  logic   rdDone,
        // Axi4Lite Bus
        input  logic    M_AXI_ACLK,
        input  logic    M_AXI_ARESETN,
        output logic    [C_M_AXI_ADDR_WIDTH-1:0] M_AXI_AWADDR,
        output logic    M_AXI_AWVALID,
        input  logic    M_AXI_AWREADY,
        output logic    [C_M_AXI_DATA_WIDTH-1:0] M_AXI_WDATA,
        output logic    [3:0] M_AXI_WSTRB,
        output logic    M_AXI_WVALID,
        input  logic    M_AXI_WREADY,
        output logic    [C_M_AXI_ADDR_WIDTH-1:0] M_AXI_ARADDR,
        output logic    M_AXI_ARVALID,
        input  logic    M_AXI_ARREADY,
        input  logic    [C_M_AXI_DATA_WIDTH-1:0] M_AXI_RDATA,
        input  logic    [1:0] M_AXI_RRESP,    /// did not use???
        input  logic    M_AXI_RVALID,   /// did not use???
        output logic    M_AXI_RREADY,
        input  logic    [1:0] M_AXI_BRESP,  /// did not use???
        input  logic    M_AXI_BVALID, /// did not use???
        output logic    M_AXI_BREADY
    );

    //FSM State
    typedef enum logic [3:0] {IDLE, WR1, WR2, WR3, WR4, RD1, RD2} statetype;
    statetype nextState, currState;
    //Write Flops
    logic [C_M_AXI_DATA_WIDTH-1:0] wrDataD, wrDataQ;
    logic [C_M_AXI_ADDR_WIDTH-1:0] wrAddrD, wrAddrQ;
    logic [C_M_AXI_DATA_WIDTH-1:0] rdDataD, rdDataQ; ///////////
    logic [C_M_AXI_ADDR_WIDTH-1:0] rdAddrD, rdAddrQ; ///////////
   
    // Sequential Logic
    always_ff @ (posedge(M_AXI_ACLK)) begin
        if ( ! M_AXI_ARESETN) begin
            currState <= IDLE;
            wrDataQ <= 0;
            wrAddrQ <= 0; 
            rdDataQ <= 0; ///////////
            rdAddrQ <= 0; ///////////
        end else begin
            currState <= nextState;
            wrDataQ <= wrDataD;
            wrAddrQ <= wrAddrD;
            rdDataQ <= rdDataD; ///////////
            rdAddrQ <= rdAddrD; ///////////
        end
    end
   
   // Combinational Logic   
    always_comb begin
        nextState = currState;
        wrDataD = wrDataQ;
        wrAddrD = wrAddrQ;
        rdDataD = rdDataQ; ///////////
        rdAddrD = rdAddrQ; ///////////
        
        M_AXI_AWADDR = 0;
        M_AXI_AWVALID  = 0;
        M_AXI_WDATA = 0;
        M_AXI_WVALID = 0;
        
        M_AXI_ARVALID = 0;
        M_AXI_RREADY = 0;
        
        M_AXI_ARADDR = 0;
        M_AXI_BREADY = 0;
        M_AXI_WSTRB = 0;
        rdData = 0;
        rdDone = 0;
        wrDone = 0;    
   
        case(currState)
            IDLE: begin
                if (wr) begin
                    wrDataD = wrData;
                    wrAddrD = wrAddr;
                    nextState = WR1;       
                end
                if (rd) begin
                    nextState = RD1;       
                end
            end
            WR1: begin
                   M_AXI_AWADDR = wrAddrQ;
                   M_AXI_AWVALID = 1;
                   M_AXI_WDATA = wrDataQ;
                   M_AXI_WVALID = 1;
                   M_AXI_WSTRB = 'b1111;
                   if (M_AXI_AWREADY && M_AXI_WREADY) begin
                    nextState = WR2;
                   end
            end
            WR2: begin
                 nextState = WR3;
            end
            WR3: begin
                nextState = WR4;
            end
            WR4: begin
                M_AXI_BREADY = 1;
                wrDone = 1;
                nextState = IDLE;
            end
            RD1: begin
                M_AXI_ARADDR = rdAddrQ;
                M_AXI_ARVALID = 1;
                if (M_AXI_ARREADY) begin
                    nextState = RD2;
                end
            end
            RD2: begin
                M_AXI_RREADY = 1;
                rdDone = 1;
                rdData = M_AXI_RDATA;
                nextState = IDLE;
            end
            default: begin
                nextState = IDLE;
            end
        endcase
    end
endmodule 
