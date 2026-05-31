`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/20/2026 11:47:47 AM
// Design Name: 
// Module Name: Encrypt_AES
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

//module Encrypt_AES(
//    input clk,
//    input rst,
//    input start,
//    input logic [7:0] sbox [0:255],
//    input aes key,
//    input aes plain_t,
//    output logic en_next,
//    output aes data_r
//    );
    
//    logic enable;
//    aes data_tmp;
//    aes plain_key;
    
//    assign plain_key = plain_t ^ key;
    
//    SubBytes SUBBYTES(
//        .clk(clk),
//        .rst(rst),
//        .start(start),
//        .sbox(sbox),
//        .plain_t(plain_key),
//        .en_MixColumns(enable),
//        .sub_aes(data_tmp)
//    );
    
//    MixColumns MIXCOLUMNS (
//        .clk(clk),
//        .en_MixColumns(enable),
//        .plain_t(data_tmp),
//        .en_next(en_next),
//        .Mix_aes(data_r)
//    );
//endmodule


module Encrypt_AES(
    input logic clk,
    input logic rst,
    input logic start,

    input logic       sbox_we,
    input logic [7:0] sbox_addr,
    input logic [7:0] sbox_wdata,

    input aes key,
    input aes plain_t,

    output logic en_next,
    output aes data_r
);

    logic enable;
    aes data_tmp;
    aes plain_key;

    assign plain_key = plain_t ^ key;

    SubBytes SUBBYTES(
        .clk(clk),
        .rst(rst),
        .start(start),

        .sbox_we(sbox_we),
        .sbox_addr(sbox_addr),
        .sbox_wdata(sbox_wdata),

        .plain_t(plain_key),
        .en_MixColumns(enable),
        .sub_aes(data_tmp)
    );

    MixColumns MIXCOLUMNS(
        .clk(clk),
        .en_MixColumns(enable),
        .plain_t(data_tmp),
        .en_next(en_next),
        .Mix_aes(data_r)
    );

endmodule