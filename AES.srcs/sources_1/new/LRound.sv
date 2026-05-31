`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/23/2026 08:20:53 PM
// Design Name: 
// Module Name: LRound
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

//module LRound(
//    input clk,
//    input rst,
//    input en_Lr,
//    input aes plain_t,
//    input logic [7:0] sbox [0:255],
//    input aes key,
//    (* ram_style = "distributed" *)output logic en_RK,
//    (* ram_style = "distributed" *)output aes LR_aes
//    );
    
//    (* ram_style = "distributed" *)aes p_txt;
//    (* ram_style = "distributed" *)logic en_tmp;
    
//    always_ff @(posedge clk)begin
//        if(en_Lr)
//            p_txt <= plain_t ^ key;
//        en_tmp <= en_Lr;
//    end
    
//    SubBytes subbytes_shift(
//        .clk(clk),                 
//        .rst(rst),        
//        .sbox(sbox),         
//        .start(en_tmp),               
//        .plain_t(p_txt),   
//        .en_MixColumns(en_RK),
//        .sub_aes(LR_aes)         
//    );
//endmodule


module LRound(
    input logic clk,
    input logic rst,
    input logic en_Lr,

    input logic       sbox_we,
    input logic [7:0] sbox_addr,
    input logic [7:0] sbox_wdata,

    input aes plain_t,
    input aes key,

    output logic en_RK,
    output aes LR_aes
);

    aes p_txt;
    logic en_tmp;

    always_ff @(posedge clk) begin
        if(en_Lr)
            p_txt <= plain_t ^ key;
        en_tmp <= en_Lr;
    end

    SubBytes subbytes_shift(
        .clk(clk),
        .rst(rst),

        .sbox_we(sbox_we),
        .sbox_addr(sbox_addr),
        .sbox_wdata(sbox_wdata),

        .start(en_tmp),
        .plain_t(p_txt),
        .en_MixColumns(en_RK),
        .sub_aes(LR_aes)
    );

endmodule