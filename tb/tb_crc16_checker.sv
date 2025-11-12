`timescale 1ns/1ps

import crc_pkg::*;

module tb_crc16_checker;

    logic clk =   0;
    always #5 clk = ~clk;   // 100 MHz

    logic rst_n;

    localparam  int DATA_WIDTH = 48;
    logic                       valid;
    logic   [DATA_WIDTH-1:0]    data_in;
    logic   [15:0]              crc_in;
    logic                       crc_valid, crc_error;

    crc16_checker #(.DATA_WIDTH(DATA_WIDTH)) dut (.*);

    // drive one transaction
    task automatic drive_and_check(input logic [DATA_WIDTH-1:0] d, input bit good);
        logic [15:0] golden;
        begin
            golden = crc16_ccitt(d, 16'hFFFF);

            data_in = d;
            // if good, use calculated val, else use calculated val w/ 1 bit flipped
            crc_in = good ? golden : (golden ^ 16'h0001);   // flip a bit to force error
            valid = 1'b1;
            @(posedge clk);
            valid = 1'b0;

            // wait cycle for dut to register
            @(posedge clk);

            if (good) begin // crc_valid should be 1 bc crc should be correct
                assert(crc_valid && !crc_error)
                else    $fatal(1, "expected VALID for d=%h golden=%h crc_in=%h", d, golden, crc_in);
            end else begin
                assert (!crc_valid && crc_error) // crc_valid should be 0 bc crc shouldn't match
                else   $fatal(1, "expected ERROR for d=%h golden=%h crc_in=%h", d, golden, crc_in);
            end
        end
    endtask

    initial begin
        // init
        rst_n   = 0;
        valid   = 0;
        data_in = '0;
        crc_in  = '0;

        // release reset
        repeat(2) @(posedge clk);
        rst_n = 1;
        @(posedge clk);

        // directed tests
        drive_and_check(48'h0123_4567_89AB, 1); // good crc
        drive_and_check(48'h0123_4567_89AB, 0); // bad crc
        drive_and_check(48'h0000_0000_0000, 1);
        drive_and_check(48'hFFFF_FFFF_FFFF, 1);

        // random tests
        repeat(10) begin
            automatic   logic   [47:0]  r = {$urandom, $urandom} >> 16; // urand is 32 bits, 64 bits - 16 bits = 48
            drive_and_check(r, 1);
            drive_and_check(r, 0);
        end

        $display("all crc16 checker tests PASSED.");
        $finish;
    end
endmodule