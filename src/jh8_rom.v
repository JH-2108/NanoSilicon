module jh8_rom (
    input wire clk,
    input wire [7:0] address,
    output wire [7:0] instruction,
    input wire [7:0] immediate_address,
    output wire [7:0] immediate_data,
    input wire write_enable,
    input wire [3:0] write_address,
    input wire [7:0] write_data
);

    reg [7:0] memory [0:7];

    integer i;

    initial begin
        for (i = 0; i < 8; i = i + 1)
            memory[i] = 8'h00;
    end

    always @(posedge clk) begin
        if (write_enable && !write_address[3])
            memory[write_address[2:0]] <= write_data;
    end

    assign instruction =
        (address[7:3] == 5'b00000)
        ? memory[address[2:0]]
        : 8'h00;

    assign immediate_data =
        (immediate_address[7:3] == 5'b00000)
        ? memory[immediate_address[2:0]]
        : 8'h00;

endmodule
