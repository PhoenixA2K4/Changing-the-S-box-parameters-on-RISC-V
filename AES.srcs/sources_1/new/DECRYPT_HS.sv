`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/25/2026 12:59:09 PM
// Design Name: 
// Module Name: DECRYPT_HS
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

//module DECRYPT_HS(
//    input clk,
//    input rst,
//    input start,
//    input logic [7:0] inv_sbox [0:255],
//    input logic[0 : 10][127 : 0] key,  
//    input aes plain_t,
//    output aes data_out,
//    output aes_valid,
//    output ready_o
//    );
    
    
//    logic [8 : 0]enable;
//    logic [8 : 0]en_s;
//    logic[8 : 0][127 : 0]p_txt;
//    logic[8 : 0][127 : 0]p_txt_next;
//    logic [127 : 0] data_lr;
//    logic done_k;
////    logic[0 : 10][127 : 0] key;  
////    logic [127 : 0] key [0 : 10];  
////    logic [0 : 9][127:0] tmp_round_key;
//    logic done;
    
    
//    assign enable[0] = start;
////    assign key[10] = key_e;
//    assign p_txt[0] = plain_t ^ key[9];
////    assign key[9] = tmp_round_key[9];
    
//    genvar k;
//        for(k = 0; k < 8; k++)begin
//            assign enable[k + 1] = en_s[k];
//            assign p_txt[k + 1] = p_txt_next[k];
//        end
    
//    genvar i;
//    generate 
//        for(i = 0; i < 9; i++)begin: round
//            Decrypt_AES decrypt(    
//                .clk(clk),         
//                .rst(rst),           
//                .start(enable[i]),   
//                .inv_sbox(inv_sbox),      
//                .round_key(key[i]),       
//                .plain_t(p_txt[i]),   
//                .en_next(en_s[i]),
//                .data_r(p_txt_next[i])    
//            );
//        end: round
//    endgenerate
    
////    Key_Expansion KEY_EXPANSION(
////        .clk(clk),                            
////        .start(start),                          
////        .key(key_e),                  
////        .en_R(done_k),                    
////        .round_key(tmp_round_key)
////    );
    
//    Inv_LRound LAST_ROUND (
//        .clk(clk),        
//        .rst(rst), 
//        .inv_sbox(inv_sbox),
//        .start(en_s[8]),       
//        .plain_t(p_txt_next[8]), 
//        .round_key(key[10]),     
//        .done(done),
//        .data_r(data_lr)  
//    );
    
    
//     HANDSHAKE HAND_SHAKES(
//        .clk(clk),          
//        .rst(rst),          
//        .start(start),        
//        .in_valid(done),     
//        .data_in(data_lr),  
//        .data_out(data_out),
//        .aes_valid(aes_valid),   
//        .ready_o(ready_o)      
//    );
    
    
////    genvar r;
////    generate
////        for (r = 0; r < 9; r++) begin : map_key_bridge
////            assign key[r] = tmp_round_key[8 - r];
////        end
////    endgenerate
    
//endmodule


module DECRYPT_HS(
    input logic clk,
    input logic rst,
    input logic start,

    input logic       inv_sbox_we,
    input logic [7:0] inv_sbox_addr,
    input logic [7:0] inv_sbox_wdata,

    input logic [0:10][127:0] key,
    input aes plain_t,

    output aes data_out,
    output logic aes_valid,
    output logic ready_o
);

    logic [8:0] enable;
    logic [8:0] en_s;

    logic [8:0][127:0] p_txt;
    logic [8:0][127:0] p_txt_next;

    logic [127:0] data_lr;
    logic done;

    assign enable[0] = start;
    assign p_txt[0]  = plain_t ^ key[9];

    genvar k;
    generate
        for(k = 0; k < 8; k = k + 1) begin : connect_round
            assign enable[k + 1] = en_s[k];
            assign p_txt[k + 1]  = p_txt_next[k];
        end
    endgenerate

    genvar i;
    generate
        for(i = 0; i < 9; i = i + 1) begin : round
            Decrypt_AES decrypt(
                .clk(clk),
                .rst(rst),
                .start(enable[i]),

                .inv_sbox_we(inv_sbox_we),
                .inv_sbox_addr(inv_sbox_addr),
                .inv_sbox_wdata(inv_sbox_wdata),

                .round_key(key[i]),
                .plain_t(p_txt[i]),
                .en_next(en_s[i]),
                .data_r(p_txt_next[i])
            );
        end
    endgenerate

    Inv_LRound LAST_ROUND (
        .clk(clk),
        .rst(rst),
        .start(en_s[8]),

        .inv_sbox_we(inv_sbox_we),
        .inv_sbox_addr(inv_sbox_addr),
        .inv_sbox_wdata(inv_sbox_wdata),

        .plain_t(p_txt_next[8]),
        .round_key(key[10]),
        .done(done),
        .data_r(data_lr)
    );

    HANDSHAKE HAND_SHAKES(
        .clk(clk),
        .rst(rst),
        .start(start),
        .in_valid(done),
        .data_in(data_lr),
        .data_out(data_out),
        .aes_valid(aes_valid),
        .ready_o(ready_o)
    );

endmodule