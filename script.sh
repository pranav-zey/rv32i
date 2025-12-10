#!/bin/bash

iverilog -o rv32i_sim \ 
    tb_rv32i_core.v \ 
    rv32i_core.v \ 
    register_file.v \ 
    alu.v \ 
    immediate_gen.v \ 
    branch_unit.v \ 
    control_unit.v \ 
    instruction_memory.v \ 
    data_memory.v

vvp rv32i_sim

gtkwave rv32i_core.vcd 



