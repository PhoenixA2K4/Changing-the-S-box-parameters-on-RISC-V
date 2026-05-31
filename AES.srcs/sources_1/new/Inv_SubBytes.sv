`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/24/2026 09:12:11 PM
// Design Name: 
// Module Name: Inv_SubBytes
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

//module Inv_SubBytes(
//    input clk,
//    input rst,
//    input start,
//    input logic [7:0] inv_sbox [0:255],
//    input aes_words plain_t,
//    output logic en_InvMix,
//    output aes sub_aes
//    );
    
//    aes_words p_txt;
    
    
//    assign p_txt.w3 =  { inv_sbox[plain_t.w3.b3], inv_sbox[plain_t.w0.b2], inv_sbox[plain_t.w1.b1], inv_sbox[plain_t.w2.b0] };
//    assign p_txt.w2 =  { inv_sbox[plain_t.w2.b3], inv_sbox[plain_t.w3.b2], inv_sbox[plain_t.w0.b1], inv_sbox[plain_t.w1.b0] };
//    assign p_txt.w1 =  { inv_sbox[plain_t.w1.b3], inv_sbox[plain_t.w2.b2], inv_sbox[plain_t.w3.b1], inv_sbox[plain_t.w0.b0] };
//    assign p_txt.w0 =  { inv_sbox[plain_t.w0.b3], inv_sbox[plain_t.w1.b2], inv_sbox[plain_t.w2.b1], inv_sbox[plain_t.w3.b0] };
    
    
//    always_ff @(posedge clk)begin
//        if(!rst)
//            sub_aes <= '0;
//        else begin
//            if(start)
//                sub_aes <= p_txt;
//            en_InvMix <= start;
//        end
//    end
//endmodule

module INV_SBOX_RAM(
    input  logic       clk,

    input  logic       we,
    input  logic [7:0] waddr,
    input  logic [7:0] wdata,

    input  logic [7:0] raddr,
    output logic [7:0] rdata
);

    (* ram_style = "distributed" *)
    logic [7:0] mem [0:255];

    always_ff @(posedge clk) begin
        if (we)
            mem[waddr] <= wdata;
    end

    assign rdata = mem[raddr];

endmodule


module Inv_SubBytes(
    input  logic clk,
    input  logic rst,
    input  logic start,

    input  logic       inv_sbox_we,
    input  logic [7:0] inv_sbox_addr,
    input  logic [7:0] inv_sbox_wdata,

    input  aes_words plain_t,
    output logic en_InvMix,
    output aes sub_aes
);

    aes_words p_txt;

    INV_SBOX_RAM is0  (.clk(clk), .we(inv_sbox_we), .waddr(inv_sbox_addr), .wdata(inv_sbox_wdata), .raddr(plain_t.w3.b3), .rdata(p_txt.w3.b3));
    INV_SBOX_RAM is1  (.clk(clk), .we(inv_sbox_we), .waddr(inv_sbox_addr), .wdata(inv_sbox_wdata), .raddr(plain_t.w0.b2), .rdata(p_txt.w3.b2));
    INV_SBOX_RAM is2  (.clk(clk), .we(inv_sbox_we), .waddr(inv_sbox_addr), .wdata(inv_sbox_wdata), .raddr(plain_t.w1.b1), .rdata(p_txt.w3.b1));
    INV_SBOX_RAM is3  (.clk(clk), .we(inv_sbox_we), .waddr(inv_sbox_addr), .wdata(inv_sbox_wdata), .raddr(plain_t.w2.b0), .rdata(p_txt.w3.b0));

    INV_SBOX_RAM is4  (.clk(clk), .we(inv_sbox_we), .waddr(inv_sbox_addr), .wdata(inv_sbox_wdata), .raddr(plain_t.w2.b3), .rdata(p_txt.w2.b3));
    INV_SBOX_RAM is5  (.clk(clk), .we(inv_sbox_we), .waddr(inv_sbox_addr), .wdata(inv_sbox_wdata), .raddr(plain_t.w3.b2), .rdata(p_txt.w2.b2));
    INV_SBOX_RAM is6  (.clk(clk), .we(inv_sbox_we), .waddr(inv_sbox_addr), .wdata(inv_sbox_wdata), .raddr(plain_t.w0.b1), .rdata(p_txt.w2.b1));
    INV_SBOX_RAM is7  (.clk(clk), .we(inv_sbox_we), .waddr(inv_sbox_addr), .wdata(inv_sbox_wdata), .raddr(plain_t.w1.b0), .rdata(p_txt.w2.b0));

    INV_SBOX_RAM is8  (.clk(clk), .we(inv_sbox_we), .waddr(inv_sbox_addr), .wdata(inv_sbox_wdata), .raddr(plain_t.w1.b3), .rdata(p_txt.w1.b3));
    INV_SBOX_RAM is9  (.clk(clk), .we(inv_sbox_we), .waddr(inv_sbox_addr), .wdata(inv_sbox_wdata), .raddr(plain_t.w2.b2), .rdata(p_txt.w1.b2));
    INV_SBOX_RAM is10 (.clk(clk), .we(inv_sbox_we), .waddr(inv_sbox_addr), .wdata(inv_sbox_wdata), .raddr(plain_t.w3.b1), .rdata(p_txt.w1.b1));
    INV_SBOX_RAM is11 (.clk(clk), .we(inv_sbox_we), .waddr(inv_sbox_addr), .wdata(inv_sbox_wdata), .raddr(plain_t.w0.b0), .rdata(p_txt.w1.b0));

    INV_SBOX_RAM is12 (.clk(clk), .we(inv_sbox_we), .waddr(inv_sbox_addr), .wdata(inv_sbox_wdata), .raddr(plain_t.w0.b3), .rdata(p_txt.w0.b3));
    INV_SBOX_RAM is13 (.clk(clk), .we(inv_sbox_we), .waddr(inv_sbox_addr), .wdata(inv_sbox_wdata), .raddr(plain_t.w1.b2), .rdata(p_txt.w0.b2));
    INV_SBOX_RAM is14 (.clk(clk), .we(inv_sbox_we), .waddr(inv_sbox_addr), .wdata(inv_sbox_wdata), .raddr(plain_t.w2.b1), .rdata(p_txt.w0.b1));
    INV_SBOX_RAM is15 (.clk(clk), .we(inv_sbox_we), .waddr(inv_sbox_addr), .wdata(inv_sbox_wdata), .raddr(plain_t.w3.b0), .rdata(p_txt.w0.b0));

    always_ff @(posedge clk) begin
        if(!rst)
            sub_aes <= '0;
        else begin
            if(start)
                sub_aes <= p_txt;
            en_InvMix <= start;
        end
    end

endmodule