
`timescale 1ns/1ps

module tb_sync_fifo;

    parameter DATA_WIDTH = 8;
    parameter DEPTH = 8;

    reg clk;
    reg rst;
    reg wr_en;
    reg rd_en;
    reg [DATA_WIDTH-1:0] data_in;

    wire [DATA_WIDTH-1:0] data_out;
    wire full;
    wire empty;

    integer i;
    reg [DATA_WIDTH-1:0] expected;

    // DUT instantiation
    sync_fifo #(
        .DATA_WIDTH(DATA_WIDTH),
        .DEPTH(DEPTH)
    ) dut (
        .clk(clk),
        .rst(rst),
        .wr_en(wr_en),
        .rd_en(rd_en),
        .data_in(data_in),
        .data_out(data_out),
        .full(full),
        .empty(empty)
    );

    // Clock generation
    always #5 clk = ~clk;

    // Write task
    task write_data(input [DATA_WIDTH-1:0] data);
    begin
        @(negedge clk);
        wr_en = 1;
        data_in = data;

        @(posedge clk);
        #1;
        wr_en = 0;
    end
    endtask

    // Read task
    task read_data(input [DATA_WIDTH-1:0] exp_data);
    begin
        @(negedge clk);
        rd_en = 1;

        @(posedge clk);
        #1;

        if (data_out === exp_data)
            $display("PASS: Read Data = %h", data_out);
        else begin
            $display("FAIL: Expected = %h, Got = %h",
                     exp_data, data_out);
            $finish;
        end

        rd_en = 0;
    end
    endtask

    // Main test sequence
    initial begin

        clk = 0;
        rst = 1;
        wr_en = 0;
        rd_en = 0;
        data_in = 0;

        // Reset test
        repeat(2) @(posedge clk);
        #1;
        rst = 0;

        $display("\n--- FIFO TEST STARTED ---");

        // Write eight values
        $display("\nWriting Data:");

        for (i = 0; i < DEPTH; i = i + 1) begin
            write_data(i + 8'h10);
        end

        #1;

        // Check full flag
        if (full)
            $display("PASS: FIFO FULL detected");
        else begin
            $display("FAIL: FIFO FULL not detected");
            $finish;
        end

        // Attempt write when full
        $display("\nAttempting Write When FULL:");
        write_data(8'hFF);

        // Read all stored values
        $display("\nReading Data:");

        for (i = 0; i < DEPTH; i = i + 1) begin
            read_data(i + 8'h10);
        end

        #1;

        // Check empty flag
        if (empty)
            $display("PASS: FIFO EMPTY detected");
        else begin
            $display("FAIL: FIFO EMPTY not detected");
            $finish;
        end

        // Attempt read when empty
        $display("\nAttempting Read When EMPTY:");

        @(negedge clk);
        rd_en = 1;

        @(posedge clk);
        #1;
        rd_en = 0;

        if (empty)
            $display("PASS: Empty FIFO protected");
        else begin
            $display("FAIL: Empty flag error");
            $finish;
        end

        // Simultaneous read and write test
        $display("\nSimultaneous Read/Write Test:");

        write_data(8'hA5);
        write_data(8'hB5);

        @(negedge clk);
        wr_en = 1;
        rd_en = 1;
        data_in = 8'hC5;

        @(posedge clk);
        #1;

        if (data_out === 8'hA5)
            $display("PASS: Simultaneous Read/Write");
        else begin
            $display("FAIL: Simultaneous Read/Write");
            $finish;
        end

        wr_en = 0;
        rd_en = 0;

        $display("\n--- ALL FIFO TESTS COMPLETED ---");

        #10;
        $finish;

    end

endmodule
