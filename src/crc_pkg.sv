package crc_pkg;
    function automatic logic [15:0] crc16_ccitt 
        (
            input logic [47:0] data,    // input data
            input logic [15:0] crc_init // init crc val
        );

        logic [15:0] crc;
        logic bit_val;
        integer i;

        crc = crc_init;

        for (i = 47; i >= 0; i--) begin
            bit_val = data[i] ^ crc[15];    // xor data bit w/ crc msb
            crc = {crc[14:0], 1'b0};        // shift left
            if (bit_val) begin
                crc = crc ^ 16'h1021;       // xor w/ polynomial
            end
        end
        
        return crc;
    endfunction
endpackage


