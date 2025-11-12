module tb_fifo;
    logic           clk, rst_n, wr_en, rd_en;
    logic   [63:0]  wr_data, rd_data;
    logic   [3:0]   count;
    logic           full, empty;

    synchronous_fifo #(.DATA_WIDTH(64), .DEPTH(8)) dut (.*);

    initial clk = 0;
    always #5 clk = ~clk;   // 10ns period

    initial begin
        rst_n = 0;
        wr_en = 0;
        rd_en = 0;
        #20 rst_n = 1;

        repeat(5) begin
            @(posedge clk);
            wr_en = 1;
            wr_data = $random;
        end
        wr_en = 0;

        #50;

        repeat(5) begin
            @(posedge clk);
            rd_en = 1;
        end

        #50 $finish;
    end
endmodule