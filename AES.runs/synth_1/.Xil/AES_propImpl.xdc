set_property SRC_FILE_INFO {cfile:/home/doanduy/VIVADO/AES_mines/AES.srcs/constrs_1/new/AES.xdc rfile:../../../AES.srcs/constrs_1/new/AES.xdc id:1} [current_design]
set_property src_info {type:XDC file:1 line:3 export:INPUT save:INPUT read:READ} [current_design]
create_pblock pblock_1
add_cells_to_pblock [get_pblocks pblock_1] -top
resize_pblock [get_pblocks pblock_1] -add {SLICE_X4Y6:SLICE_X79Y159}
resize_pblock [get_pblocks pblock_1] -add {DSP48_X0Y4:DSP48_X2Y63}
resize_pblock [get_pblocks pblock_1] -add {RAMB18_X0Y63:RAMB18_X2Y4}
resize_pblock [get_pblocks pblock_1] -add {RAMB36_X0Y31:RAMB36_X2Y2}
