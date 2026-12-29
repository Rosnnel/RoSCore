`timescale 1ns / 1ps
// Diseno y desarrollo docente: Eng. Rosnnel Moncada.
// Uso academico con atribucion: conservar este reconocimiento.
// Si se modifica, identificar los cambios y su responsable.
module DemoTB;
    reg clk = 0, reset = 1;
    wire [31:0] result;
    BasicRV32I dut(.clk(clk),.reset(reset),.RA0(result));
    always #5 clk = ~clk;
    initial
    begin
        repeat(2) @(negedge clk);
        reset = 0;
        repeat(60) @(negedge clk);
        if(result !== 32'd55) $fatal(1,"x10=%h",result);
        if(dut.CurrentPC !== 32'd20) $fatal(1,"pc=%h",dut.CurrentPC);
        $display("PASS RV32I x10=55");
        $finish;
    end
endmodule
