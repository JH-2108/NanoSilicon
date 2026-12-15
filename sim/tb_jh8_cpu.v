`timescale 1ns/1ps
module tb_jh8_cpu;
    reg clk;
    reg rst_n;
    reg [7:0] ui_in;
    reg [7:0] uio_in;

    wire [7:0] uo_out;
    wire [7:0] uio_out;
    wire [7:0] uio_oe;
    integer cycles;

    tt_um_nanosilicon uut (
        .ui_in(ui_in),
        .uo_out(uo_out),
        .uio_in(uio_in),
        .uio_out(uio_out),
        .uio_oe(uio_oe),
        .ena(1'b1),
        .clk(clk),
        .rst_n(rst_n)
    );

    always #5 clk = ~clk;

    task load_byte;
        input [7:0] value;
        begin
            @(negedge clk);
            ui_in = value;
            uio_in[2] = 1'b0;
            @(negedge clk);
            uio_in[2] = 1'b1;
            @(posedge clk);
            #1;
            @(negedge clk);
            uio_in[2] = 1'b0;
            @(posedge clk);
            #1;
        end
    endtask
    initial begin
        $dumpfile("sim/nanosilicon_cpu.vcd");
        $dumpvars(0, tb_jh8_cpu);
        clk = 0;
        rst_n = 0;
        ui_in = 8'h00;
        uio_in = 8'h00;
        cycles = 0;

        repeat (2) @(posedge clk);

        @(negedge clk);
        rst_n = 1;
        uio_in[1] = 1'b1;
        uio_in[3] = 1'b1;
        @(posedge clk);
        #1;

        @(negedge clk);
        uio_in[3] = 1'b0;

        $display("Loading program through Tiny Tapeout inputs...");

        load_byte(8'h20);
        load_byte(8'h2A);
        load_byte(8'hD0);
        load_byte(8'h90);
        load_byte(8'hC4);
        load_byte(8'h90);
        load_byte(8'h00);
        load_byte(8'hF0);
        $display("Program loading completed.");

        @(negedge clk);
        uio_in[1] = 1'b0;

        $display("");
        $display("Starting JH-8 execution");
        $display("Cycle | PC | Halt");

        while (uio_out[0] !== 1'b1 && cycles < 100) begin
            @(posedge clk);
            #1;

            cycles = cycles + 1;

            $display(
                "%5d | %h | %b",
                cycles,
                uo_out,
                uio_out[0]
            );
        end

        $display("R0 = %d", uut.cpu.registers.registers[0]);
        $display("R1 = %d", uut.cpu.registers.registers[1]);
        $display("RAM[144] = %d", uut.cpu.ram.memory[144]);
        $display("Final PC = %d", uo_out);
        $display("Halted = %b", uio_out[0]);

        if (uio_out[0] !== 1'b1)
            $display("FAIL: CPU did not halt");
        else if (uut.cpu.registers.registers[0] !== 8'd42)
            $display("FAIL: R0 incorrect");
        else if (uut.cpu.registers.registers[1] !== 8'd42)
            $display("FAIL: R1 incorrect");
        else if (uut.cpu.ram.memory[144] !== 8'd42)
            $display("FAIL: RAM[144] incorrect");
        else if (uo_out !== 8'd8)
            $display("FAIL: Final PC incorrect");
        else
            $display("PASSED: External program loading and CPU execution successful");

        $finish;
    end
endmodule
