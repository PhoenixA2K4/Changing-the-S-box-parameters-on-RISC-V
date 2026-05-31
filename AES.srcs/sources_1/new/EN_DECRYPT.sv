`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/23/2026 02:35:51 PM
// Design Name: 
// Module Name: Encrypt_Top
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

//module EN_DECRYPT(
//    input clk,           
//    input rst,           
//    input start,        
//    input aes key_e,   
//    input logic [7:0] sbox [0:255],
//    input logic [7:0] inv_sbox [0:255], 
//    input aes plain_t,   
//    output logic done,
//    output aes data_r,  
//    output aes data_de,  
//    output ready_de,
//    output valid_de
//    );
    
//    logic done_k, done_tmp;
//    logic [8 : 0]enable;
//    logic [8 : 0]en_s;
//    logic[8 : 0][127 : 0]p_txt;
//    logic[8 : 0][127 : 0]p_txt_next;
//    logic [127 : 0] data_lr, data_tmp;
////    logic[0 : 10][127 : 0] key;  
//    logic [0 : 10][127 : 0] key ;  
//    logic [0 : 9][127:0] tmp_round_key;
//    logic [9 : 0][127:0] rev_round_key;
    
    
//    assign enable[0] = start;
//    assign key[0] = key_e;
//    assign p_txt[0] = plain_t;
//    assign done = done_tmp;
    
//    genvar s;
//    generate
//        for ( s = 0;  s<= 9; s++) begin : reverse_assignment
//            assign rev_round_key[s] = tmp_round_key[s];
//        end
//    endgenerate
    
    
//    genvar k;
//        for(k = 0; k < 8; k++)begin
//            assign enable[k + 1] = en_s[k];
//            assign p_txt[k + 1] = p_txt_next[k];
//        end
//    genvar i;
    
    
//    generate 
//        for(i = 0; i < 9; i++)begin: round
//            Encrypt_AES encrypt(
//                .clk(clk),         
//                .rst(rst),        
//                .sbox(sbox),
//                .start(enable[i]),         
//                .key(key[i]),       
//                .plain_t(p_txt[i]),   
//                .en_next(en_s[i]),
//                .data_r(p_txt_next[i])    
//            );
//        end: round
//    endgenerate
    
    
//    LRound LAST_ROUND (
//        .clk(clk),        
//        .rst(rst),
//        .sbox(sbox),
//        .en_Lr(en_s[8]),       
//        .plain_t(p_txt_next[8]), 
//        .key(key[9]),     
//        .en_RK(done_tmp),
//        .LR_aes(data_lr)  
//    );
    
    
//    assign data_tmp = data_lr ^ key[10];
//    assign data_r = data_tmp;
    
    
//    Key_Expansion KEY_EXPANSION(
//        .clk(clk),                            
//        .start(start),          
//        .sbox(sbox),                       
//        .key(key_e),                  
//        .en_R(done_k),                    
//        .round_key(tmp_round_key)
//    );
    
//    DECRYPT_HS DECRYPT (
//        .clk(clk),                       
//        .rst(rst),                       
//        .start(done_tmp),          
//        .inv_sbox(inv_sbox),                   
//        .key({rev_round_key[8:0],rev_round_key[9],key_e}),
//        .plain_t(data_tmp),               
//        .data_out(data_de),             
//        .aes_valid(valid_de),                
//        .ready_o(ready_de)                   
//    );
    
//    genvar r;
//    generate
//        for (r = 0; r < 10; r++) begin : map_key_bridge
//            assign key[r + 1] = tmp_round_key[r];
//        end
//    endgenerate
//endmodule


module EN_DECRYPT(
    input logic clk,
    input logic rst,
    input logic start,

    input aes key_e,

    input logic       sbox_we,
    input logic [7:0] sbox_addr,
    input logic [7:0] sbox_wdata,

    input logic       inv_sbox_we,
    input logic [7:0] inv_sbox_addr,
    input logic [7:0] inv_sbox_wdata,

    input aes plain_t,

    output logic done,
    output aes data_r,
    output aes data_de,
    output logic ready_de,
    output logic valid_de
);

    logic done_k, done_tmp;
    logic [8:0] enable;
    logic [8:0] en_s;

    logic [8:0][127:0] p_txt;
    logic [8:0][127:0] p_txt_next;

    logic [127:0] data_lr, data_tmp;

    logic [0:10][127:0] key;
    logic [0:9][127:0] tmp_round_key;
    logic [9:0][127:0] rev_round_key;

    assign enable[0] = start;
    assign key[0]    = key_e;
    assign p_txt[0]  = plain_t;
    assign done      = done_tmp;

    genvar s;
    generate
        for (s = 0; s <= 9; s = s + 1) begin : reverse_assignment
            assign rev_round_key[s] = tmp_round_key[s];
        end
    endgenerate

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
            Encrypt_AES encrypt(
                .clk(clk),
                .rst(rst),
                .start(enable[i]),

                .sbox_we(sbox_we),
                .sbox_addr(sbox_addr),
                .sbox_wdata(sbox_wdata),

                .key(key[i]),
                .plain_t(p_txt[i]),
                .en_next(en_s[i]),
                .data_r(p_txt_next[i])
            );
        end
    endgenerate

    LRound LAST_ROUND (
        .clk(clk),
        .rst(rst),
        .en_Lr(en_s[8]),

        .sbox_we(sbox_we),
        .sbox_addr(sbox_addr),
        .sbox_wdata(sbox_wdata),

        .plain_t(p_txt_next[8]),
        .key(key[9]),
        .en_RK(done_tmp),
        .LR_aes(data_lr)
    );

    assign data_tmp = data_lr ^ key[10];
    assign data_r   = data_tmp;

    Key_Expansion KEY_EXPANSION(
        .clk(clk),
        .start(start),

        .sbox_we(sbox_we),
        .sbox_addr(sbox_addr),
        .sbox_wdata(sbox_wdata),

        .key(key_e),
        .en_R(done_k),
        .round_key(tmp_round_key)
    );

    DECRYPT_HS DECRYPT (
        .clk(clk),
        .rst(rst),
        .start(done_tmp),

        .inv_sbox_we(inv_sbox_we),
        .inv_sbox_addr(inv_sbox_addr),
        .inv_sbox_wdata(inv_sbox_wdata),

        .key({rev_round_key[8:0], rev_round_key[9], key_e}),
        .plain_t(data_tmp),
        .data_out(data_de),
        .aes_valid(valid_de),
        .ready_o(ready_de)
    );

    genvar r;
    generate
        for (r = 0; r < 10; r = r + 1) begin : map_key_bridge
            assign key[r + 1] = tmp_round_key[r];
        end
    endgenerate

endmodule