`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/19/2026 01:34:43 PM
// Design Name: 
// Module Name: MixColumns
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
`include "MATRIX_pkg.sv"
import SBOX_pkg ::*;
import MATRIX_pkg :: *;


//module MixColumns(
//    input clk,
//    input en_MixColumns,
//    input aes_words plain_t,
//    output aes Mix_aes
//    );
    
//    aes_words p_txt;
    
//    function word mix_words;
//        input aes_bytes x;
//        logic [7 : 0] y0,y1,y2,y3;
//        logic [7 : 0] a0,a1,a2,a3;
//    begin
//        a0 = x.b3;
//        a1 = x.b2;
//        a2 = x.b1;
//        a3 = x.b0;
        
//        y0 = (m2(a0) ^ m3(a1)) ^ (a2 ^ a3);
//        y1 = (a0 ^ m2(a1)) ^ (m3(a2) ^ a3);
//        y2 = (a0 ^ a1) ^ (m2(a2) ^ m3(a3));
//        y3 = (m3(a0) ^ a1) ^ (a2 ^ m2(a3));
        
//        mix_words = {y0,y1,y2,y3};
//    end
//    endfunction
    
//    assign p_txt.w3 = mix_words(plain_t.w3);
//    assign p_txt.w2 = mix_words(plain_t.w2);
//    assign p_txt.w1 = mix_words(plain_t.w1);
//    assign p_txt.w0 = mix_words(plain_t.w0);
    
//    always_ff @(posedge clk)begin
//        if(en_MixColumns)
//            Mix_aes <= p_txt;
//    end
//endmodule 

module MixColumns(
    input clk,
    input logic en_MixColumns,
    input aes_words plain_t,
    output logic en_next,
    output aes Mix_aes
    );
    
    aes_words p_txt;

    function aes_bytes mix_single_word;
        input aes_bytes x;
        logic [7:0] a0, a1, a2, a3;
        logic [7:0] xt0, xt1, xt2, xt3;
        
        a0 = x.b3;
        a1 = x.b2;
        a2 = x.b1;
        a3 = x.b0;
        
        xt0 = (a0[7] == 1'b1) ? ((a0 << 1) ^ 8'h1b) : (a0 << 1);
        xt1 = (a1[7] == 1'b1) ? ((a1 << 1) ^ 8'h1b) : (a1 << 1);
        xt2 = (a2[7] == 1'b1) ? ((a2 << 1) ^ 8'h1b) : (a2 << 1);
        xt3 = (a3[7] == 1'b1) ? ((a3 << 1) ^ 8'h1b) : (a3 << 1);
        
        mix_single_word.b3 = xt0 ^ (xt1 ^ a1) ^ (a2 ^ a3);         
        mix_single_word.b2 = (a0 ^ xt1) ^ (xt2 ^ a2) ^ a3;          
        mix_single_word.b1 = (a0 ^ a1) ^ xt2 ^ (xt3 ^ a3);  
        mix_single_word.b0 = (xt0 ^ a0) ^ (a1 ^ a2) ^ xt3;        
        
        
    endfunction

    assign p_txt.w3 = mix_single_word(plain_t.w3);
    assign p_txt.w2 = mix_single_word(plain_t.w2);
    assign p_txt.w1 = mix_single_word(plain_t.w1);
    assign p_txt.w0 = mix_single_word(plain_t.w0);
    

    always_ff @(posedge clk) begin
        if (en_MixColumns)
            Mix_aes <= p_txt;
        en_next <= en_MixColumns;
    end

endmodule

