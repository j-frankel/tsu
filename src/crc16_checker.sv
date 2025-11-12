import crc_pkg::*;

module crc16_checker #(
    parameter DATA_WIDTH = 48
) (
    input   logic                       clk,
    input   logic                       rst_n,
    input   logic                       valid,
    input   logic   [DATA_WIDTH-1:0]    data_in,
    input   logic   [15:0]              crc_in,
    output  logic                       crc_valid,
    output  logic                       crc_error
);

    logic   [15:0]  computed_crc;

    always_ff @( posedge clk or negedge rst_n ) begin : blockName
        if (!rst_n) begin
            crc_valid <= 1'b0;
            crc_error <= 1'b0;
        end else if (valid) begin
            computed_crc = crc16_ccitt(data_in, 16'hFFFF);
            crc_valid <= (computed_crc == crc_in);
            crc_error <= (computed_crc != crc_in);
        end else begin
            crc_valid <= 1'b0;
            crc_error <= 1'b0;
        end
    end
endmodule