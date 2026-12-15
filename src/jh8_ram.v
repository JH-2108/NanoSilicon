module jh8_ram (
    input wire clk,
    input wire write_enable,
    input wire [7:0] address,
    input wire [7:0] write_data,
    output wire [7:0] read_data
);

    reg [7:0] memory [0:7];

    assign read_data = memory[address[2:0]];

    genvar i;
    generate
        for (i = 0; i < 8; i = i + 1) begin : ram_write
            always @(posedge clk) begin
                if (write_enable && (address[2:0] == i))
                    memory[i] <= write_data;
            end
        end
    endgenerate

endmodule
