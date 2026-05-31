`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/19/2026 12:49:12 PM
// Design Name: 
// Module Name: SubBytes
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

//module SubBytes(
//    input clk,
//    input rst,
//    input start,
//    input logic [7:0] sbox [0:255],
//    input aes_words plain_t,
//    output logic en_MixColumns,
//    (* ram_style = "distributed" *)output aes sub_aes
//    );
        
//    (* ram_style = "distributed" *)aes_words p_txt;
    
  
//    assign p_txt.w3 =  { sbox[plain_t.w3.b3], sbox[plain_t.w2.b2], sbox[plain_t.w1.b1], sbox[plain_t.w0.b0] };
//    assign p_txt.w2 =  { sbox[plain_t.w2.b3], sbox[plain_t.w1.b2], sbox[plain_t.w0.b1], sbox[plain_t.w3.b0] };
//    assign p_txt.w1 =  { sbox[plain_t.w1.b3], sbox[plain_t.w0.b2], sbox[plain_t.w3.b1], sbox[plain_t.w2.b0] };
//    assign p_txt.w0 =  { sbox[plain_t.w0.b3], sbox[plain_t.w3.b2], sbox[plain_t.w2.b1], sbox[plain_t.w1.b0] };
   
    
//    always_ff @(posedge clk)begin
//        if(!rst)
//            sub_aes <= '0;
//        else begin
//            if(start)
//                sub_aes <= p_txt;
//            en_MixColumns <= start;
//        end
//    end
//endmodule

module SBOX_RAM(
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


module SubBytes(
    input logic clk,
    input logic rst,
    input logic start,

    input logic       sbox_we,
    input logic [7:0] sbox_addr,
    input logic [7:0] sbox_wdata,

    input aes_words plain_t,

    output logic en_MixColumns,
    output aes sub_aes
);

    aes_words p_txt;

    SBOX_RAM s0  (.clk(clk), .we(sbox_we), .waddr(sbox_addr), .wdata(sbox_wdata), .raddr(plain_t.w3.b3), .rdata(p_txt.w3.b3));
    SBOX_RAM s1  (.clk(clk), .we(sbox_we), .waddr(sbox_addr), .wdata(sbox_wdata), .raddr(plain_t.w2.b2), .rdata(p_txt.w3.b2));
    SBOX_RAM s2  (.clk(clk), .we(sbox_we), .waddr(sbox_addr), .wdata(sbox_wdata), .raddr(plain_t.w1.b1), .rdata(p_txt.w3.b1));
    SBOX_RAM s3  (.clk(clk), .we(sbox_we), .waddr(sbox_addr), .wdata(sbox_wdata), .raddr(plain_t.w0.b0), .rdata(p_txt.w3.b0));

    SBOX_RAM s4  (.clk(clk), .we(sbox_we), .waddr(sbox_addr), .wdata(sbox_wdata), .raddr(plain_t.w2.b3), .rdata(p_txt.w2.b3));
    SBOX_RAM s5  (.clk(clk), .we(sbox_we), .waddr(sbox_addr), .wdata(sbox_wdata), .raddr(plain_t.w1.b2), .rdata(p_txt.w2.b2));
    SBOX_RAM s6  (.clk(clk), .we(sbox_we), .waddr(sbox_addr), .wdata(sbox_wdata), .raddr(plain_t.w0.b1), .rdata(p_txt.w2.b1));
    SBOX_RAM s7  (.clk(clk), .we(sbox_we), .waddr(sbox_addr), .wdata(sbox_wdata), .raddr(plain_t.w3.b0), .rdata(p_txt.w2.b0));

    SBOX_RAM s8  (.clk(clk), .we(sbox_we), .waddr(sbox_addr), .wdata(sbox_wdata), .raddr(plain_t.w1.b3), .rdata(p_txt.w1.b3));
    SBOX_RAM s9  (.clk(clk), .we(sbox_we), .waddr(sbox_addr), .wdata(sbox_wdata), .raddr(plain_t.w0.b2), .rdata(p_txt.w1.b2));
    SBOX_RAM s10 (.clk(clk), .we(sbox_we), .waddr(sbox_addr), .wdata(sbox_wdata), .raddr(plain_t.w3.b1), .rdata(p_txt.w1.b1));
    SBOX_RAM s11 (.clk(clk), .we(sbox_we), .waddr(sbox_addr), .wdata(sbox_wdata), .raddr(plain_t.w2.b0), .rdata(p_txt.w1.b0));

    SBOX_RAM s12 (.clk(clk), .we(sbox_we), .waddr(sbox_addr), .wdata(sbox_wdata), .raddr(plain_t.w0.b3), .rdata(p_txt.w0.b3));
    SBOX_RAM s13 (.clk(clk), .we(sbox_we), .waddr(sbox_addr), .wdata(sbox_wdata), .raddr(plain_t.w3.b2), .rdata(p_txt.w0.b2));
    SBOX_RAM s14 (.clk(clk), .we(sbox_we), .waddr(sbox_addr), .wdata(sbox_wdata), .raddr(plain_t.w2.b1), .rdata(p_txt.w0.b1));
    SBOX_RAM s15 (.clk(clk), .we(sbox_we), .waddr(sbox_addr), .wdata(sbox_wdata), .raddr(plain_t.w1.b0), .rdata(p_txt.w0.b0));

    always_ff @(posedge clk) begin
        if(!rst)
            sub_aes <= '0;
        else begin
            if(start)
                sub_aes <= p_txt;
            en_MixColumns <= start;
        end
    end

endmodule

