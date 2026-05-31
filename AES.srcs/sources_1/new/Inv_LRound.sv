`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/25/2026 12:24:45 PM
// Design Name: 
// Module Name: Inv_LRound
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
import SBOX_pkg ::* ;

//module Inv_LRound(
//    input clk,
//    input rst,
//    input start,
//    input logic [7:0] inv_sbox [0:255],
//    input aes round_key,
//    input aes plain_t,
//    output logic done,
//    output aes data_r
//    );
    
//    aes p_txt;
//    assign data_r = p_txt ^ round_key;
    
//    Inv_SubBytes inv_subbytes(
//        .clk(clk),              
//        .rst(rst),              
//        .start(start),   
//        .inv_sbox(inv_sbox),         
//        .plain_t(plain_t),
//        .en_InvMix(done), 
//        .sub_aes(p_txt)      
//    );
//endmodule
`timescale 1ns / 1ps

`include "SBOX_pkg.sv"
import SBOX_pkg::*;

module Inv_LRound(
    input logic clk,
    input logic rst,
    input logic start,

    input logic       inv_sbox_we,
    input logic [7:0] inv_sbox_addr,
    input logic [7:0] inv_sbox_wdata,

    input aes round_key,
    input aes plain_t,

    output logic done,
    output aes data_r
);

    aes p_txt;

    assign data_r = p_txt ^ round_key;

    Inv_SubBytes inv_subbytes(
        .clk(clk),
        .rst(rst),
        .start(start),

        .inv_sbox_we(inv_sbox_we),
        .inv_sbox_addr(inv_sbox_addr),
        .inv_sbox_wdata(inv_sbox_wdata),

        .plain_t(plain_t),
        .en_InvMix(done),
        .sub_aes(p_txt)
    );

endmodule