
`timescale 1ns/1ps

module tb_async_fifo;

    parameter DATA_WIDTH = 8;
    parameter ADDR_WIDTH = 3;

    reg wr_clk, rd_clk;
    reg rst;
    reg wr_en, rd_en;
    reg [DATA_WIDTH-1:0] data_in;

    wire [DATA_WIDTH-1:0] data_out;
    wire full, empty;

    integer i;

    // DUT instantiation
    async_fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .ADDR_WIDTH(ADDR_WIDTH)
    ) dut (
        .wr_clk(wr_clk),
        .rd_clk(rd_clk),
        .rst(rst),
        .wr_en(wr_en),
        .rd_en(rd_en),
        .data_in(data_in),
        .data_out(data_out),
        .full(full),
        .empty(empty)
    );

    // Write clock: 10 ns period
    always #5 wr_clk = ~wr_clk;

    // Read clock: 14 ns period
    always #7 rd_clk = ~rd_clk;

    initial begin

        wr_clk = 0;
        rd_clk = 0;
        rst = 1;
        wr_en = 0;
        rd_en = 0;
        data_in = 0;

        // Reset
        #20;
        rst = 0;

        $display("\n--- ASYNCHRONOUS FIFO TEST ---");

        // Write 8 data values
        $display("\nWriting Data:");

        for (i = 0; i < 8; i = i + 1) begin
            @(negedge wr_clk);
            wr_en = 1;
            data_in = 8'h10 + i;

            @(negedge wr_clk);
            wr_en = 0;
        end

        // Wait for write domain
        repeat(2) @(posedge wr_clk);
        #1;

        if (full)
            $display("PASS: FIFO FULL detected");
        else begin
            $display("FAIL: FIFO FULL not detected");
            $finish;
        end

        // Read all stored data
        $display("\nReading Data:");

        for (i = 0; i < 8; i = i + 1) begin
            @(negedge rd_clk);
            rd_en = 1;

            @(posedge rd_clk);
            #1;

            if (data_out === (8'h10 + i))
                $display("PASS: Read Data = %h", data_out);
            else begin
                $display("FAIL: Expected = %h, Got = %h",
                         8'h10 + i, data_out);
                $finish;
            end

            @(negedge rd_clk);
            rd_en = 0;
        end

        // Allow synchronized pointer to update
        repeat(3) @(posedge wr_clk);
        #1;

        if (empty)
            $display("PASS: FIFO EMPTY detected");
        else begin
            $display("FAIL: FIFO EMPTY not detected");
            $finish;
        end

        $display("\n--- ASYNCHRONOUS FIFO TEST COMPLETED ---");

        #20;
        $finish;

    end

endmodule
