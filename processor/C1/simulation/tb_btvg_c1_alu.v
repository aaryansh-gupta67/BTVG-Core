`timescale 1ns/1ps
module tb_btvg_c1_alu;
    reg [31:0] a,b;
    reg [3:0] operation;
    wire [31:0] result;
    wire zero;
    btvg_c1_alu dut(.a(a),.b(b),.operation(operation),.result(result),.zero(zero));
    initial begin
        a=7; b=5; operation=0; #1;
        if(result!==12) $fatal(1,"ADD failed");
        operation=1; #1;
        if(result!==2) $fatal(1,"SUB failed");
        operation=2; #1;
        if(result!==(a&b)) $fatal(1,"AND failed");
        operation=3; #1;
        if(result!==(a|b)) $fatal(1,"OR failed");
        operation=4; #1;
        if(result!==(a^b)) $fatal(1,"XOR failed");
        a=32'hffff_ffff; b=1; operation=0; #1;
        if(result!==0 || zero!==1'b1) $fatal(1,"Zero flag failed");
        $display("BTVG:Core C1 ALU tests passed.");
        $finish;
    end
endmodule
