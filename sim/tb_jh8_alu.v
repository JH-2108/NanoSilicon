`timescale 1ns/1ps
module tb_jh8_alu;
    reg [7:0] a, b;
    reg [3:0] alu_op;
    wire [7:0] result;
    wire carry;
    wire zero_flag;
    wire negative_flag;
    integer i, j;
    integer errors;
    reg [8:0] expected;

    jh8_alu uut (
        .a(a),
        .b(b),
        .alu_op(alu_op),
        .result(result),
        .carry(carry),
        .zero_flag(zero_flag),
        .negative_flag(negative_flag)
    );
    initial begin
        errors = 0;
        a = 0;
        b = 0;
        alu_op = 0;

        alu_op = 4'h3;
        for (i = 0; i < 256; i = i + 1) begin
            for (j = 0; j < 256; j = j + 1) begin
                a = i;
                b = j;
                expected = i + j;
                #1;

                if (result !== expected[7:0] ||
                    carry !== expected[8]) begin
                    errors = errors + 1;
                    if (errors <= 10)
                        $display("ADD ERROR: %d + %d", i, j);
                end
            end
        end

        alu_op = 4'h4;
        for (i = 0; i < 256; i = i + 1) begin
            for (j = 0; j < 256; j = j + 1) begin
                a = i;
                b = j;
                expected = {1'b0, i} + {1'b0, ~j[7:0]} + 9'd1;
                #1;

                if (result !== expected[7:0] ||
                    carry !== expected[8]) begin
                    errors = errors + 1;
                    if (errors <= 10)
                        $display("SUB ERROR: %d - %d", i, j);
                end
            end
        end

        a = 8'hA5;
        b = 8'h3C;

        alu_op = 4'h5; #1;
        if (result !== 8'h24) errors = errors + 1; 

        alu_op = 4'h6; #1;
        if (result !== 8'hBD) errors = errors + 1;

        alu_op = 4'h7; #1;
        if (result !== 8'h99) errors = errors + 1;

        alu_op = 4'h8; #1; 
        if (result !== 8'h5A) errors = errors + 1; 

        if (errors == 0)
            $display("PASS: All 131072 arithmetic tests passed.");
        else
            $display("FAIL: %0d errors detected.", errors);

        $finish;
    end
endmodule
