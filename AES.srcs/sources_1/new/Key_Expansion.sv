`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/20/2026 11:38:48 PM
// Design Name: 
// Module Name: Key_Expansion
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

//module Key_Expansion(
//    input clk,
//    input start,
//    input logic [7:0] sbox [0:255],
//    input aes_words key,
//    output logic en_R,
//    output logic [0 : 9][127:0] round_key
//    );
    
//    logic [9 : 0]enable;
//    logic [9 : 0]en_s;
//    logic [9 : 0][127 : 0]key_t;
//    logic [9 : 0][127 : 0] round_key_t;
    
//    assign enable[0] = start;
//    assign en_R = en_s[9];  
    
    
//    assign key_t[0] = key;
//    assign round_key[9] = round_key_t[9];
    
//    genvar k;
    
//    for(k = 0; k < 9; k++)begin
//        assign enable[k + 1] = en_s[k];
//        assign key_t[k + 1] = round_key_t[k];
//        assign round_key[k] = round_key_t[k];
//    end
    
//    genvar i;
    
//    generate
//        for(i = 0; i < 10; i++)begin : round
//            CREATE_KEY KEY(
//                .clk(clk),
//                .start(enable[i]),
//                .sbox(sbox),
//                .key(key_t[i]),
//                .r_con(rcon[i]),
//                .en_R(en_s[i]),
//                .round_key(round_key_t[i])
//            );
//        end: round
//    endgenerate
    
    
//endmodule


module Key_Expansion(
    input logic clk,
    input logic start,

    input logic       sbox_we,
    input logic [7:0] sbox_addr,
    input logic [7:0] sbox_wdata,

    input aes_words key,

    output logic en_R,
    output logic [0:9][127:0] round_key
);

    logic [9:0] enable;
    logic [9:0] en_s;

    logic [9:0][127:0] key_t;
    logic [9:0][127:0] round_key_t;

    assign enable[0] = start;
    assign en_R      = en_s[9];

    assign key_t[0]     = key;
    assign round_key[9] = round_key_t[9];

    genvar k;
    generate
        for(k = 0; k < 9; k = k + 1) begin : connect_round
            assign enable[k + 1] = en_s[k];
            assign key_t[k + 1]  = round_key_t[k];
            assign round_key[k]  = round_key_t[k];
        end
    endgenerate

    genvar i;
    generate
        for(i = 0; i < 10; i = i + 1) begin : round

            CREATE_KEY KEY(
                .clk(clk),
                .start(enable[i]),

                .sbox_we(sbox_we),
                .sbox_addr(sbox_addr),
                .sbox_wdata(sbox_wdata),

                .key(key_t[i]),
                .r_con(rcon[i]),
                .en_R(en_s[i]),
                .round_key(round_key_t[i])
            );

        end
    endgenerate

endmodule