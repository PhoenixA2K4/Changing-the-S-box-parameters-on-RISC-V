`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 05/19/2026 01:38:11 PM
// Design Name: 
// Module Name: MATRIX_pkg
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
`ifndef MATRIX_PKG_SV
`define MATRIX_PKG_SV
`include "SBOX_pkg.sv"
import SBOX_pkg :: * ;

package MATRIX_pkg ;
    
//    function [7:0] m2;
//        input [7:0] a;
//    begin
//        m2[0] = a[7];
//        m2[1] = a[0] ^ a[7];
//        m2[2] = a[1];
//        m2[3] = a[2] ^ a[7];
//        m2[4] = a[3] ^ a[7];
//        m2[5] = a[4];
//        m2[6] = a[5];
//        m2[7] = a[6];
//    end
//    endfunction


//    function [7:0] m3;
//        input [7:0] a;
//    begin
//        m3[0] = a[0] ^ a[7];
//        m3[1] = a[0] ^ a[1] ^ a[7];
//        m3[2] = a[1] ^ a[2];
//        m3[3] = a[2] ^ a[3] ^ a[7];
//        m3[4] = a[3] ^ a[4] ^ a[7];
//        m3[5] = a[4] ^ a[5];
//        m3[6] = a[5] ^ a[6];
//        m3[7] = a[6] ^ a[7];
//    end
//    endfunction


function [7:0] xtime;
    input [7:0] a;
    begin
        xtime = {a[6:0],1'b0};
        if(a[7])
            xtime = xtime ^ 8'h1B;
    end
endfunction


function [7:0] m2;
    input [7:0] a;
    begin
        m2 = xtime(a);
    end
endfunction


function [7:0] m4;
    input [7:0] a;
    begin
        m4 = m2(m2(a));
    end
endfunction


function [7:0] m8;
    input [7:0] a;
    begin
        m8 = m2(m4(a));
    end
endfunction


function [7:0] m09;
    input [7:0] a;
    begin
        m09 = m8(a) ^ a;
    end
endfunction


function [7:0] m0B;
    input [7:0] a;
    begin
        m0B = m8(a) ^ m2(a) ^ a;
    end
endfunction


function [7:0] m0D;
    input [7:0] a;
    begin
        m0D = m8(a) ^ m4(a) ^ a;
    end
endfunction


function [7:0] m0E;
    input [7:0] a;
    begin
        m0E = m8(a) ^ m4(a) ^ m2(a);
    end
endfunction
    
endpackage : MATRIX_pkg
`endif
