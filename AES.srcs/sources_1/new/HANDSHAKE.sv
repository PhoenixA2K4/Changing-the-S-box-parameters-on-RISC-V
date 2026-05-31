`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/21/2026 05:03:41 PM
// Design Name: 
// Module Name: Hand_Shakes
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
`include "SBOX_pkg.sv"
import SBOX_pkg ::*;

module HANDSHAKE(
    input clk,
    input rst,
    input start,
    input in_valid,
    input aes data_in,
    output aes data_out,
    output aes_valid,
    output ready_o
    );
    
    aes data_q = '0;
    logic valid_q = '0;
    logic ready_q = 1'b1;
    
    assign data_out = data_q;
    assign aes_valid = valid_q;
    assign ready_o = ready_q;
    
    always_ff @(posedge clk)begin
        if(!rst) begin
            data_q <= '0;
            valid_q <= '0;
            ready_q <= '1;
        end
        else
            valid_q <= '0;
            
            if(start)begin
                ready_q <= '0;
            end
                
            if(in_valid)begin
                data_q <= data_in;
                valid_q <= '1;
                ready_q <= '1;
            end
    end
    
endmodule
