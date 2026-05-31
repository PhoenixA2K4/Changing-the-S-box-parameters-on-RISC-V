`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/20/2026 10:53:02 PM
// Design Name: 
// Module Name: CREATE_KEY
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

//module CREATE_KEY(
//    input clk,
//    input start,
//    input logic [7:0] sbox [0:255],
//    input aes_words key,
//    input word r_con,
//    output logic en_R,
//    output aes_words round_key
//    );
    
//    aes key_o;
//    logic en_ER;
//    word trans_enc;
    
    
//    Trans TRANS (
//        .clk(clk),
//        .start(start),
//        .sbox(sbox),
//        .key(key),
//        .r_con(r_con),
//        .key_o(key_o),
//        .en_ER(en_ER),
//        .trans_enc(trans_enc)
//    );
    
    
//    Expand_round EXPAND(
//        .clk(clk),
//        .en_ER(en_ER),
//        .key(key),
//        .trans_enc(trans_enc),
//        .en_R(en_R),
//        .round_key(round_key)
//    );
//endmodule


module CREATE_KEY(
    input logic clk,
    input logic start,

    input logic       sbox_we,
    input logic [7:0] sbox_addr,
    input logic [7:0] sbox_wdata,

    input aes_words key,
    input word r_con,

    output logic en_R,
    output aes_words round_key
);

    aes_words key_o;
    logic en_ER;
    word trans_enc;

    Trans TRANS (
        .clk(clk),
        .start(start),

        .sbox_we(sbox_we),
        .sbox_addr(sbox_addr),
        .sbox_wdata(sbox_wdata),

        .key(key),
        .r_con(r_con),
        .key_o(key_o),
        .en_ER(en_ER),
        .trans_enc(trans_enc)
    );

    Expand_round EXPAND(
        .clk(clk),
        .en_ER(en_ER),
        .key(key),
        .trans_enc(trans_enc),
        .en_R(en_R),
        .round_key(round_key)
    );

endmodule