`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/20/2026 10:16:43 PM
// Design Name: 
// Module Name: Trans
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
import SBOX_pkg :: * ;

//module Trans(
//    input clk,
//    input start,
//    input aes_words key,
//    input logic [7:0] sbox [0:255],
//    input word r_con,
//    output aes_words key_o,
//    output logic en_ER,
//    output word trans_enc
//    );
    
//    aes_bytes rotword;
//    aes_bytes subword;
//    aes_bytes add_rcon;
    
//    function automatic logic [7:0] sbox_dyn;
//        input logic [2047:0] sbox;
//        input logic [7:0] idx;
//    begin
//        sbox_dyn = sbox[idx*8 +: 8];
//    end
//    endfunction
    
//    assign rotword = {key.w0.b2, key.w0.b1, key.w0.b0, key.w0.b3};
    
//    assign subword.b3 = sbox[rotword.b3];
//    assign subword.b2 = sbox[rotword.b2];
//    assign subword.b1 = sbox[rotword.b1];
//    assign subword.b0 = sbox[rotword.b0];
    
//    assign add_rcon = subword ^ r_con;
    
//    always_ff @(posedge clk)begin
//        if(start) begin
//            trans_enc <= add_rcon;
//            key_o <= key;
//        end
//        en_ER <= start;
//    end
//endmodule

module TRANS_SBOX_RAM(
    input  logic       clk,

    input  logic       we,
    input  logic [7:0] waddr,
    input  logic [7:0] wdata,

    input  logic [7:0] raddr,
    output logic [7:0] rdata
);

//    (* ram_style = "distributed" *)
    (* ram_style = "block" *)logic [7:0] mem [0:255];

    always_ff @(posedge clk) begin
        if (we)
            mem[waddr] <= wdata;
    end

    assign rdata = mem[raddr];

endmodule


module Trans(
    input  logic clk,
    input  logic start,

    input  aes_words key,

    input  logic       sbox_we,
    input  logic [7:0] sbox_addr,
    input  logic [7:0] sbox_wdata,

    input  word r_con,

    output aes_words key_o,
    output logic en_ER,
    output word trans_enc
);

    aes_bytes rotword;
    aes_bytes subword;
    aes_bytes add_rcon;

    assign rotword = {key.w0.b2, key.w0.b1, key.w0.b0, key.w0.b3};

    TRANS_SBOX_RAM ts0 (
        .clk(clk),
        .we(sbox_we),
        .waddr(sbox_addr),
        .wdata(sbox_wdata),
        .raddr(rotword.b3),
        .rdata(subword.b3)
    );

    TRANS_SBOX_RAM ts1 (
        .clk(clk),
        .we(sbox_we),
        .waddr(sbox_addr),
        .wdata(sbox_wdata),
        .raddr(rotword.b2),
        .rdata(subword.b2)
    );

    TRANS_SBOX_RAM ts2 (
        .clk(clk),
        .we(sbox_we),
        .waddr(sbox_addr),
        .wdata(sbox_wdata),
        .raddr(rotword.b1),
        .rdata(subword.b1)
    );

    TRANS_SBOX_RAM ts3 (
        .clk(clk),
        .we(sbox_we),
        .waddr(sbox_addr),
        .wdata(sbox_wdata),
        .raddr(rotword.b0),
        .rdata(subword.b0)
    );

    assign add_rcon = subword ^ r_con;

    always_ff @(posedge clk) begin
        if(start) begin
            trans_enc <= add_rcon;
            key_o <= key;
        end
        en_ER <= start;
    end

endmodule