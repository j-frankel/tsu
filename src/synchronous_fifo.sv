module syncrhonous_fifo 
    #(
        parameter   DATA_WIDTH  = 64,   // width of each entry
        parameter   DEPTH       = 256,  // how many total entries 
        localparam  PTR_WIDTH   = $clog2(DEPTH) // pointer size log2(DEPTH)     
    ) (
        input   logic                       clk,
        input   logic                       rst_n,  // active low
        input   logic                       wr_en,
        input   logic   [DATA_WIDTH-1:0]    wr_data,
        output  logic                       full,
        input   logic                       rd_en,
        output  logic   [DATA_WIDTH-1:0]    rd_data,
        output  logic                       empty,
        output  logic   [PTR_WIDTH:0]       count       // current occupancy
    );

    // memory arr
    logic   [DATA_WIDTH-1:0]    fifo_mem    [0:DEPTH-1];    // arr of DEPTH, DATA_WIDTH sized entries, indexed 0 to DEPTH-1

    // ptrs
    logic   [PTR_WIDTH-1:0] wr_ptr;
    logic   [PTR_WIDTH-1:0] rd_ptr;

    // counter
    logic   [PTR_WIDTH:0]   fifo_count; // extra bit for full count

    // full/empty logic
    assign  full    =   (fifo_count == DEPTH);
    assign  empty   =   (fifo_count == 0);
    assign  count   =   fifo_count;
        
    // write logic
    always_ff @( posedge clk or negedge rst_n ) begin
        if (!rst_n) begin
            wr_ptr <= '0;   // set entire write ptr to 0
        end else if (wr_en && !full) begin
            fifo_mem[wr_ptr] <= wr_data;    // store data
            wr_ptr <= wr_ptr + 1'b1;        // inc ptr
        end
    end

    // read logic
    always_ff @( posedge clk or negedge rst_n ) begin
        if (!rst_n) begin
            rd_ptr  <=  '0;                 // set entire readd ptr to 0
            rd_data <=  '0;                 // clear read data
        end else if (rd_en && !empty) begin
            rd_data <= fifo_mem[rd_ptr];    // fetch data
            rd_ptr <= rd_ptr + 1'b1;        // inc ptr
        end
    end

    // counter logic
    always_ff @( posedge clk or negedge rst_n ) begin
        if (!rst_n) begin
            fifo_count  <=  '0; // clear count
        end else begin
            case ({wr_en && !full, rd_en && !empty})
                2'b10:      fifo_count  <=  fifo_count + 1'b1;  // write only
                2'b10:      fifo_count  <=  fifo_count - 1'b1;  // read only
                default:    fifo_count  <=  fifo_count;         // no change
            endcase
        end
    end
endmodule