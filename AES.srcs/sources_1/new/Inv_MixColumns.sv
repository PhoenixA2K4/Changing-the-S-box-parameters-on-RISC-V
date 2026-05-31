`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/24/2026 09:03:37 PM
// Design Name: 
// Module Name: Inv_MixColumns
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
import SBOX_pkg :: *;
import MATRIX_pkg :: *;

module Inv_MixColumns(
    input clk,
    input logic en_InvMix,
    input aes_words plain_t,
    output logic en_next,
    output aes Mix_aes
    );
    
    
    aes_words p_txt;
    
    function [31:0] inv_mix_word;

        input [31:0] x;

        reg [7:0] a0,a1,a2,a3;
        reg [7:0] y0,y1,y2,y3;

    begin

        a0 = x[31:24];
        a1 = x[23:16];
        a2 = x[15:8];
        a3 = x[7:0];

        y0 = m0E(a0) ^ m0B(a1) ^ m0D(a2) ^ m09(a3);
        y1 = m09(a0) ^ m0E(a1) ^ m0B(a2) ^ m0D(a3);
        y2 = m0D(a0) ^ m09(a1) ^ m0E(a2) ^ m0B(a3);
        y3 = m0B(a0) ^ m0D(a1) ^ m09(a2) ^ m0E(a3);
        inv_mix_word = {y0,y1,y2,y3};

    end
    endfunction
    
    assign p_txt.w3 = inv_mix_word(plain_t.w3);
    assign p_txt.w2 = inv_mix_word(plain_t.w2);
    assign p_txt.w1 = inv_mix_word(plain_t.w1);
    assign p_txt.w0 = inv_mix_word(plain_t.w0);
    
    always_ff @(posedge clk) begin
        if (en_InvMix)
            Mix_aes <= p_txt;
        en_next <= en_InvMix;
    end
endmodule
