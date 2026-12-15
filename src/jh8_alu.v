module jh8_alu (
    input wire [7:0] a,
    input wire [7:0] b,
    input wire [3:0] alu_op,
    output reg [7:0] result,
    output reg carry,
    output wire zero_flag,
    output wire negative_flag
);
    wire subtract;
    wire [7:0] arithmetic_b;
    wire [8:0] arithmetic_result;
    assign subtract = (alu_op == 4'h4);
    assign arithmetic_b = b ^ {8{subtract}};

    assign arithmetic_result =
        {1'b0, a} +
        {1'b0, arithmetic_b} +
        {8'b0, subtract};

    always @(*) begin
        result = 8'b0;
        carry = 1'b0;
        case (alu_op)
            4'h3: begin
                result = arithmetic_result[7:0];
                carry = arithmetic_result[8];
            end
            4'h4: begin
                result = arithmetic_result[7:0];
                carry = arithmetic_result[8];
            end
            4'h5: result = a & b;
            4'h6: result = a | b;
            4'h7: result = a ^ b;
            4'h8: result = ~a;

            default: begin
                result = 8'b0;
                carry = 1'b0;
            end
        endcase
    end
    assign zero_flag = (result == 8'b0);
    assign negative_flag = result[7];
endmodule
