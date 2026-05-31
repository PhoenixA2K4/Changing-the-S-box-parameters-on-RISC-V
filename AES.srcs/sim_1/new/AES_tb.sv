`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/23/2026 01:59:54 PM
// Design Name: 
// Module Name: Encrypt_tb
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

import SBOX_pkg::*;

module AES_tb;

    logic clk;
    logic rst;
    logic start;

    logic       sbox_we;
    logic [7:0] sbox_addr;
    logic [7:0] sbox_wdata;

    logic       inv_sbox_we;
    logic [7:0] inv_sbox_addr;
    logic [7:0] inv_sbox_wdata;

    logic [2047:0] sbox_table;
    logic [2047:0] inv_sbox_table;

    aes key_e;
    aes plain_t;
    aes data_out;
    aes data_de;

    logic valid_de;
    logic ready_de;
    logic aes_valid;
    logic ready_o;

    AES DUT (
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

        .data_out(data_out),
        .data_de(data_de),
        .aes_valid(aes_valid),
        .valid_de(valid_de),
        .ready_de(ready_de),
        .ready_o(ready_o)
    );

    always #5 clk = ~clk;

    task automatic load_sbox_byte(
        input logic [7:0] addr,
        input logic [7:0] data
    );
    begin
        @(negedge clk);
        sbox_addr  = addr;
        sbox_wdata = data;
        sbox_we    = 1'b1;

        @(negedge clk);
        sbox_we    = 1'b0;
        sbox_addr  = 8'h00;
        sbox_wdata = 8'h00;
    end
    endtask

    task automatic load_inv_sbox_byte(
        input logic [7:0] addr,
        input logic [7:0] data
    );
    begin
        @(negedge clk);
        inv_sbox_addr  = addr;
        inv_sbox_wdata = data;
        inv_sbox_we    = 1'b1;

        @(negedge clk);
        inv_sbox_we    = 1'b0;
        inv_sbox_addr  = 8'h00;
        inv_sbox_wdata = 8'h00;
    end
    endtask

    task automatic load_all_sbox;
        integer i;
    begin
        for (i = 0; i < 256; i = i + 1) begin
            load_sbox_byte(i[7:0], sbox_table[2047 - i*8 -: 8]);
        end
    end
    endtask

    task automatic load_all_inv_sbox;
        integer i;
    begin
        for (i = 0; i < 256; i = i + 1) begin
            load_inv_sbox_byte(i[7:0], inv_sbox_table[2047 - i*8 -: 8]);
        end
    end
    endtask

    initial begin
        clk = 1'b0;
        rst = 1'b0;
        start = 1'b0;

        sbox_we = 1'b0;
        sbox_addr = 8'h00;
        sbox_wdata = 8'h00;

        inv_sbox_we = 1'b0;
        inv_sbox_addr = 8'h00;
        inv_sbox_wdata = 8'h00;

        key_e   = 128'h2b7e151628aed2a6abf7158809cf4f3c;
        plain_t = 128'h3243f6a8885a308d313198a2e0370734;

        sbox_table = 2048'h637c777bf26b6fc53001672bfed7ab76ca82c97dfa5947f0add4a2af9ca472c0b7fd9326363ff7cc34a5e5f171d8311504c723c31896059a071280e2eb27b27509832c1a1b6e5aa0523bd6b329e32f8453d100ed20fcb15b6acbbe394a4c58cfd0efaafb434d338545f9027f503c9fa851a3408f929d38f5bcb6da2110fff3d2cd0c13ec5f974417c4a77e3d645d197360814fdc222a908846eeb814de5e0bdbe0323a0a4906245cc2d3ac629195e479e7c8376d8dd54ea96c56f4ea657aae08ba78252e1ca6b4c6e8dd741f4bbd8b8a703eb5664803f60e613557b986c11d9ee1f8981169d98e949b1e87e9ce5528df8ca1890dbfe6426841992d0fb054bb16;

        inv_sbox_table = 2048'h52096ad53036a538bf40a39e81f3d7fb7ce339829b2fff87348e4344c4dee9cb547b9432a6c2233dee4c950b42fac34e082ea16628d924b2765ba2496d8bd12572f8f66486689816d4a45ccc5d65b6926c704850fdedb9da5e154657a78d9d8490d8ab008cbcd30af7e45805b8b34506d02c1e8fca3f0f02c1afbd0301138a6b3a9111414f67dcea97f2cfcef0b4e67396ac7422e7ad3585e2f937e81c75df6e47f11a711d29c5896fb7620eaa18be1bfc563e4bc6d279209adbc0fe78cd5af41fdda8338807c731b11210592780ec5f60517fa919b54a0d2de57a9f93c99cefa0e03b4dae2af5b0c8ebbb3c83539961172b047eba77d626e169146355210c7d;

        repeat (3) @(negedge clk);
        rst = 1'b1;

        load_all_sbox();
        load_all_inv_sbox();

        repeat (2) @(negedge clk);

        start = 1'b1;
        @(negedge clk);
        start = 1'b0;

        wait (aes_valid == 1'b1);
        $display("ENC = %032h", data_out);

        wait (valid_de == 1'b1);
        $display("DEC = %032h", data_de);

        #100;
        $finish;
    end

endmodule
