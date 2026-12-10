`timescale 1ns/1ps

module top;

    logic clk   = 0;
    logic rst_n = 0;
    logic wr_en = 0;
    logic rd_en = 0;

    logic [7:0] data_in = '0;
    logic [7:0] data_out;

    logic full;
    logic empty;

    fifo dut (
        .clk      (clk),
        .rst_n    (rst_n),
        .wr_en    (wr_en),
        .rd_en    (rd_en),
        .data_in  (data_in),
        .data_out (data_out),
        .full     (full),
        .empty    (empty)
    );

    always #5 clk = ~clk;


    // ========================================
    // DRIVER
    // ========================================

    task drive(
        input logic reset,
        input logic write,
        input logic read,
        input logic [7:0] data
    );

        @(negedge clk);

        rst_n   = ~reset;
        wr_en   = write;
        rd_en   = read;
        data_in = data;

        @(posedge clk);
        #2;
    endtask


    // ========================================
    // REFERENCE MODEL
    // ========================================

    logic [7:0] ref_queue[$];

    logic [7:0] expected_data;

    logic expected_full;
    logic expected_empty;

    logic write_valid;
    logic read_valid;


    function void update_model();
        if (rst_n == 0) begin
            ref_queue.delete();
            write_valid = 0;
            read_valid  = 0;
        end
        else begin
            write_valid = wr_en && (ref_queue.size() < 8);
            read_valid  = rd_en && (ref_queue.size() > 0);
            if (read_valid)
                expected_data = ref_queue.pop_front();
            if (write_valid)
                ref_queue.push_back(data_in);
        end

        expected_full  = (ref_queue.size() == 8);
        expected_empty = (ref_queue.size() == 0);

    endfunction


    // ========================================
    // SCOREBOARD
    // ========================================

    function void check_flags();
        if (full !== expected_full)
            $fatal(1,
                "Time: %0t. FULL: expected %b, actual %b",
                $time, expected_full, full
            );
        if (empty !== expected_empty)
            $fatal(1,
                "Time: %0t. EMPTY: expected %b, actual %b",
                $time, expected_empty, empty
            );
    endfunction

    function void check_data();
        if (read_valid) begin
            if (data_out !== expected_data)
                $fatal(1,
                    "Time: %0t. DATA: expected %h, actual %h",
                    $time, expected_data, data_out
                );
        end
    endfunction


    // ========================================
    // COVERAGE
    // ========================================

    bit seen[0:8][0:1][0:1];

    function void sample_coverage();
        if (rst_n == 1)
            seen[ref_queue.size()][wr_en][rd_en] = 1;
    endfunction


    function void report_coverage();
        int hits;
        hits = 0;
        for (int n = 0; n < 9; n++)
            for (int w = 0; w < 2; w++)
                for (int r = 0; r < 2; r++)
                    if (seen[n][w][r])
                        hits = hits + 1;
        $display("Coverage: %0d / 36", hits);
    endfunction


    // ========================================
    // VERIFICATION PROCCESING
    // ========================================

    always @(posedge clk) begin

        sample_coverage();

        update_model();

        #1;

        check_flags();
        check_data();

    end

    // =========================================
    // MONITOR
    // =========================================
    always @(posedge clk) begin
    #1;
    $display(
        "Time=%0t data_in=%h data_out=%h full=%b empty=%b",
        $time, data_in, data_out, full, empty
    );

    end


    // ========================================
    // GENERATOR: BASIC TESTS
    // ========================================

    // Arguments:
    // drive(reset, write, read, data)


    // Test 1. Reset empty FIFO
    task test_reset_empty();
        $display("TEST: Reset empty FIFO");
        drive(1, 0, 0, 0);
        drive(0, 0, 0, 0);
        drive(1, 0, 0, 0);
    endtask

    // Test 2. Reset full FIFO

    task test_reset_full();
        $display("TEST: Reset full FIFO");
        drive(1, 0, 0, 0);
        repeat (8)
            drive(0, 1, 0, 8'hAA);
        drive(1, 0, 0, 0);
    endtask

    // Test 3. Write one word

    task test_write();
        $display("TEST: Write one word");
        drive(1, 0, 0, 0);
        drive(0, 1, 0, 8'hFF);
    endtask

    // Test 4. Sequential write and read

    task test_write_read();
        $display("TEST: Write and read");
        drive(1, 0, 0, 0);
        drive(0, 1, 0, 8'hFF);
        drive(0, 0, 1, 0);
    endtask

    // Test 5. Fill FIFO

    task test_fill();
        $display("TEST: Fill FIFO");
        drive(1, 0, 0, 0);
        repeat (8)
            drive(0, 1, 0, 8'hFF);
    endtask


    // Test 6. Read one word from full FIFO
    task test_read_full();
        $display("TEST: Read from full FIFO");
        drive(1, 0, 0, 0);
        drive(0, 1, 0, 8'hAA);
        repeat (7)
            drive(0, 1, 0, 8'hFF);
        drive(0, 0, 1, 0);
    endtask

    // Test 7. Fill and drain FIFO

    task test_fill_drain();
        $display("TEST: Fill and drain FIFO");
        drive(1, 0, 0, 0);
        for (int i = 0; i < 8; i++)
            drive(0, 1, 0, i[7:0]);
        repeat (8)
            drive(0, 0, 1, 0);
    endtask

    // ========================================
    // GENERATOR: NORMAL OPERATION
    // ========================================

    // Test 8. Data stream

    task test_stream();
        $display("TEST: Data stream")
        drive(1, 0, 0, 0);

        // Write 6 words

        for (int i = 0; i < 6; i++)
            drive(0, 1, 0, i[7:0]);

        // Read 4 words

        repeat (4)
            drive(0, 0, 1, 0);

        // Idle cycle

        drive(0, 0, 0, 8'hFF);

        // Write another 6 words

        for (int i = 6; i < 12; i++)
            drive(0, 1, 0, i[7:0]);

        // Drain FIFO

        repeat (8)
            drive(0, 0, 1, 0);

    endtask


    // ========================================
    // GENERATOR: STRESS TESTS
    // ========================================

    // Test 9. Overflow

    task test_overflow();
        $display("TEST: Overflow");
        drive(1, 0, 0, 0);
        for (int i = 0; i < 8; i++)
            drive(0, 1, 0, i[7:0]);
        repeat (3)
            drive(0, 1, 0, 8'hFF);
        repeat (8)
            drive(0, 0, 1, 0);
    endtask

    // Test 10. Underflow

    task test_underflow();
        $display("TEST: Underflow");
        drive(1, 0, 0, 0);
        repeat (3)
            drive(0, 0, 1, 0);
        drive(0, 1, 0, 8'h55);
        drive(0, 0, 1, 0);
    endtask


    // Test 11. Simultaneous write and read

    task test_simultaneous();
        $display("TEST: Simultaneous operations");
        drive(1, 0, 0, 0);
        // Empty FIFO
        drive(0, 1, 1, 8'hAA);
        // FIFO contains one word
        drive(0, 1, 1, 8'hBB);
        // Fill FIFO up to 7 words
        repeat (6)
            drive(0, 1, 0, 8'hCC);
        // FIFO contains 7 words
        drive(0, 1, 1, 8'hDD);
        // Fill FIFO completely
        drive(0, 1, 0, 8'hEE);
        // Full FIFO
        drive(0, 1, 1, 8'hFF);
        // Drain FIFO
        repeat (7)
            drive(0, 0, 1, 0);
    endtask


    // Test 12. Reset priority
    task test_reset_priority();
        $display("TEST: Reset priority");
        drive(1, 0, 0, 0);
        drive(0, 1, 0, 8'hAA);
        drive(0, 1, 0, 8'hBB);
        // Reset, write and read simultaneously
        drive(1, 1, 1, 8'hFF);
        drive(0, 0, 0, 0);
        // Check subsequent operation
        drive(0, 1, 0, 8'h55);
        drive(0, 0, 1, 0);
    endtask

    // Test 13. Random operations

    task test_random();
        logic write;
        logic read;
        logic [7:0] data;
        $display("TEST: Random operations");
        drive(1, 0, 0, 0);
        repeat (500) begin
            write = $urandom_range(1, 0);
            read  = $urandom_range(1, 0);
            data  = $urandom_range(255, 0);
            drive(0, write, read, data);
        end
        repeat (8)
            drive(0, 0, 1, 0);
    endtask

    // ========================================
    // 12. TEST RUNNER
    // ========================================

    initial begin

        $dumpfile("fifo.vcd");
        $dumpvars(0, top);

        // Basic tests

        test_reset_empty();
        test_reset_full();
        test_write();
        test_write_read();
        test_fill();
        test_read_full();
        test_fill_drain();

        // Normal operation

        test_stream();

        // Stress tests

        test_overflow();
        test_underflow();
        test_simultaneous();
        test_reset_priority();
        test_random();

        // Results

        report_coverage();
        $display("ALL EXECUTED CHECKS PASSED");
        $finish;
    end
endmodule