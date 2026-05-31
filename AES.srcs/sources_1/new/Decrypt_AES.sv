`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/24/2026 09:29:19 PM
// Design Name: 
// Module Name: Decrypt_AES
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

//module Decrypt_AES(
//    input clk,
//    input rst,
//    input start,
//    input logic [7:0] inv_sbox [0:255],
//    input aes plain_t,
//    input aes round_key,
//    output logic en_next,
//    output aes data_r
//    );
    
//    aes p_txt, p_txt_next;
//    logic enable;
//    assign p_txt_next = p_txt ^ round_key;
    
//    Inv_SubBytes Inv_Sub (
//        .clk(clk),              
//        .rst(rst),             
//        .start(start),   
//        .inv_sbox(inv_sbox),         
//        .plain_t(plain_t),
//        .en_InvMix(enable), 
//        .sub_aes(p_txt)      
//    );
    
    
//    Inv_MixColumns Inv_Mix(
//        .clk(clk),              
//        .en_InvMix(enable),  
//        .plain_t(p_txt_next),
//        .en_next(en_next),   
//        .Mix_aes(data_r)      
//    );
    
//endmodule


module Decrypt_AES(
    input logic clk,
    input logic rst,
    input logic start,

    input logic       inv_sbox_we,
    input logic [7:0] inv_sbox_addr,
    input logic [7:0] inv_sbox_wdata,

    input aes plain_t,
    input aes round_key,

    output logic en_next,
    output aes data_r
);

    aes p_txt, p_txt_next;
    logic enable;

    assign p_txt_next = p_txt ^ round_key;

    Inv_SubBytes Inv_Sub (
        .clk(clk),
        .rst(rst),
        .start(start),

        .inv_sbox_we(inv_sbox_we),
        .inv_sbox_addr(inv_sbox_addr),
        .inv_sbox_wdata(inv_sbox_wdata),

        .plain_t(plain_t),
        .en_InvMix(enable),
        .sub_aes(p_txt)
    );

    Inv_MixColumns Inv_Mix(
        .clk(clk),
        .en_InvMix(enable),
        .plain_t(p_txt_next),
        .en_next(en_next),
        .Mix_aes(data_r)
    );

endmodule