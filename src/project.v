`default_nettype none
module tt_um_nanosilicon (
    input wire [7:0] ui_in,
    output wire [7:0] uo_out,
    input wire [7:0] uio_in,
    output wire [7:0] uio_out,
    output wire [7:0] uio_oe,
    input wire ena,
    input wire clk,
    input wire rst_n
);

    wire [7:0] pc;
    wire halted;

    wire program_load_mode;
    wire program_write_pulse;

    reg [3:0] program_write_address;
    reg write_strobe_previous;

    assign program_load_mode = uio_in[1];

    assign program_write_pulse =
        uio_in[2] && !write_strobe_previous;

    always @(posedge clk) begin
        if (!rst_n) begin
            program_write_address <= 4'd0;
            write_strobe_previous <= 1'b0;
        end
        else begin
            write_strobe_previous <= uio_in[2];

            if (program_load_mode && uio_in[3]) begin
                program_write_address <= 4'd0;
            end
            else if (program_load_mode && program_write_pulse) begin
                program_write_address <=
                    program_write_address + 4'd1;
            end
        end
    end
    jh8_cpu cpu (
        .clk(clk),
        .reset(~rst_n),
        .program_load_mode(program_load_mode),
        .program_write_enable(program_write_pulse && rst_n),
        .program_write_address(program_write_address),
        .program_write_data(ui_in),
        .pc(pc),
        .halted(halted)
    );

    assign uo_out = pc;
    assign uio_out = {7'b0, halted};
    assign uio_oe = 8'b00000001;

    wire _unused = &{ena, uio_in[7:4], 1'b0};
endmodule
`default_nettype wire
