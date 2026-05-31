//`timescale 1ns / 1ps
////////////////////////////////////////////////////////////////////////////////////
//// Company: 
//// Engineer: 
//// 
//// Create Date: 05/23/2026 09:59:41 PM
//// Design Name: 
//// Module Name: ENCRYPT_HS
//// Project Name: 
//// Target Devices: 
//// Tool Versions: 
//// Description: 
//// 
//// Dependencies: 
//// 
//// Revision:
//// Revision 0.01 - File Created
//// Additional Comments:
//// 
////////////////////////////////////////////////////////////////////////////////////
//`include "SBOX_pkg.sv"
//import SBOX_pkg ::*;

//module AES(
//    input clk,           
//    input rst,           
//    input start,            
//    input logic [2047:0] sbox_table,
//    input logic [2047:0] inv_sbox_table,
//    input aes key_e,       
//    input aes plain_t,
//    output aes data_out,
//    output aes data_de,
//    output aes_valid,
//    output valid_de,
//    output ready_de,
//    output ready_o
//    );
    
//    logic flag;
//    aes p_txt;
    
//    logic [7:0] sbox_mem     [0:255];
//    logic [7:0] inv_sbox_mem [0:255];

//    genvar i;
//    generate
//    for (i = 0; i < 256; i = i + 1) begin : GEN_SBOX_UNPACK
//        assign sbox_mem[i]     = sbox_table[i*8 +: 8];
//        assign inv_sbox_mem[i] = inv_sbox_table[i*8 +: 8];
//    end
//    endgenerate
////    genvar i;
////    generate
////        for (i = 0; i < 256; i = i + 1) begin : GEN_SBOX_UNPACK
////            assign sbox_mem[i]     = sbox_table[2047 - i*8 -: 8];
////            assign inv_sbox_mem[i] = inv_sbox_table[2047 - i*8 -: 8];
////        end
////    endgenerate
    
//    EN_DECRYPT Encrypt (
//        .clk(clk),               
//        .rst(rst),               
//        .start(start),    
//        .sbox(sbox_mem),  
//        .inv_sbox(inv_sbox_mem),       
//        .key_e(key_e),         
//        .plain_t(plain_t),       
//        .done(flag),
//        .data_r(p_txt),
//        .data_de(data_de),
//        .ready_de(ready_de),
//        .valid_de(valid_de)        
//    );
    
//    HANDSHAKE HAND_SHAKES(
//        .clk(clk),          
//        .rst(rst),          
//        .start(start),        
//        .in_valid(flag),     
//        .data_in(p_txt),  
//        .data_out(data_out),
//        .aes_valid(aes_valid),   
//        .ready_o(ready_o)      
//    );
//endmodule
`timescale 1ns / 1ps
`include "SBOX_pkg.sv"
import SBOX_pkg::*;

//module AES(
//    input  logic clk,
//    input  logic rst,
//    input  logic start,

//    // nạp SBOX từng byte
//    input  logic        sbox_we,
//    input  logic [7:0]  sbox_addr,
//    input  logic [7:0]  sbox_wdata,

//    // nạp inverse SBOX từng byte
//    input  logic        inv_sbox_we,
//    input  logic [7:0]  inv_sbox_addr,
//    input  logic [7:0]  inv_sbox_wdata,

//    input  aes key_e,
//    input  aes plain_t,

//    output aes   data_out,
//    output aes   data_de,
//    output logic aes_valid,
//    output logic valid_de,
//    output logic ready_de,
//    output logic ready_o
//);

//    logic flag;
//    aes p_txt;

//    (* ram_style = "block" *) logic [7:0] sbox_mem     [0:255];
//    (* ram_style = "block" *) logic [7:0] inv_sbox_mem [0:255];

//    always_ff @(posedge clk) begin
//        if (sbox_we)
//            sbox_mem[sbox_addr] <= sbox_wdata;

//        if (inv_sbox_we)
//            inv_sbox_mem[inv_sbox_addr] <= inv_sbox_wdata;
//    end

//    EN_DECRYPT Encrypt (
//        .clk(clk),
//        .rst(rst),
//        .start(start),
//        .sbox(sbox_mem),
//        .inv_sbox(inv_sbox_mem),
//        .key_e(key_e),
//        .plain_t(plain_t),
//        .done(flag),
//        .data_r(p_txt),
//        .data_de(data_de),
//        .ready_de(ready_de),
//        .valid_de(valid_de)
//    );

//    HANDSHAKE HAND_SHAKES (
//        .clk(clk),
//        .rst(rst),
//        .start(start),
//        .in_valid(flag),
//        .data_in(p_txt),
//        .data_out(data_out),
//        .aes_valid(aes_valid),
//        .ready_o(ready_o)
//    );
//endmodule

module AES(
    input  logic clk,
    input  logic rst,
    input  logic start,

    input  logic       sbox_we,
    input  logic [7:0] sbox_addr,
    input  logic [7:0] sbox_wdata,

    input  logic       inv_sbox_we,
    input  logic [7:0] inv_sbox_addr,
    input  logic [7:0] inv_sbox_wdata,

    input  aes key_e,
    input  aes plain_t,

    output aes   data_out,
    output aes   data_de,
    output logic aes_valid,
    output logic valid_de,
    output logic ready_de,
    output logic ready_o
);

    logic flag;
    aes p_txt;

    EN_DECRYPT Encrypt (
        .clk(clk),
        .rst(rst),
        .start(start),

        .sbox_we(sbox_we),
        .sbox_addr(sbox_addr),
        .sbox_wdata(sbox_wdata),

        .inv_sbox_we(inv_sbox_we),
        .inv_sbox_addr(inv_sbox_addr),
        .inv_sbox_wdata(inv_sbox_wdata),

        .key_e(key_e),
        .plain_t(plain_t),

        .done(flag),
        .data_r(p_txt),
        .data_de(data_de),
        .ready_de(ready_de),
        .valid_de(valid_de)
    );

    HANDSHAKE HAND_SHAKES (
        .clk(clk),
        .rst(rst),
        .start(start),
        .in_valid(flag),
        .data_in(p_txt),
        .data_out(data_out),
        .aes_valid(aes_valid),
        .ready_o(ready_o)
    );

endmodule

