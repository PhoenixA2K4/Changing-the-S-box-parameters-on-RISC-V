`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/20/2026 10:44:14 PM
// Design Name: 
// Module Name: Expand_round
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

module Expand_round(
    input clk,
    input en_ER,
    input aes_words key,
    input word trans_enc,
    output logic en_R,
    output aes round_key
    );
    
    aes_words key_tmp;
    
    assign key_tmp.w3 = trans_enc ^ key.w3;
    assign key_tmp.w2 = key_tmp.w3 ^ key.w2;
    assign key_tmp.w1 = key_tmp.w2 ^ key.w1;
    assign key_tmp.w0 = key_tmp.w1 ^ key.w0;
    
    always_ff @(posedge clk)begin
        if(en_ER)
            round_key <= key_tmp;
        en_R <= en_ER;
    end
endmodule
