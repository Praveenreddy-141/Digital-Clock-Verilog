
`timescale 1ns / 1ps

module digital_clock_tb;

    //====================================================
    // 1. INPUTS AND OUTPUTS
    //====================================================

    reg CLK100MHZ;
    reg reset;

    wire [6:0] seg;
    wire dp;
    wire [7:0] an;

    integer errors;

    //====================================================
    // 2. DEVICE UNDER TEST
    // Accelerated simulation parameters
    //====================================================

    digital_clock_top #(
        .CLK_DIV(4),
        .SCAN_DIV(2)
    ) DUT (
        .CLK100MHZ(CLK100MHZ),
        .reset(reset),
        .seg(seg),
        .dp(dp),
        .an(an)
    );

    //====================================================
    // 3. 100 MHz CLOCK GENERATION
    //====================================================

    initial begin
        CLK100MHZ = 0;
        forever #5 CLK100MHZ = ~CLK100MHZ;
    end

    //====================================================
    // 4. SEVEN SEGMENT REFERENCE DECODER
    //====================================================

    function [6:0] expected_segment;
        input [3:0] value;

        begin
            case (value)
                0: expected_segment = 7'b1000000;
                1: expected_segment = 7'b1111001;
                2: expected_segment = 7'b0100100;
                3: expected_segment = 7'b0110000;
                4: expected_segment = 7'b0011001;
                5: expected_segment = 7'b0010010;
                6: expected_segment = 7'b0000010;
                7: expected_segment = 7'b1111000;
                8: expected_segment = 7'b0000000;
                9: expected_segment = 7'b0010000;
                default: expected_segment = 7'b1111111;
            endcase
        end
    endfunction

    //====================================================
    // 5. DISPLAY CURRENT TIME
    //====================================================

    task display_time;
        begin
            $display(
                "TIME = %0d%0d:%0d%0d:%0d%0d",
                DUT.hours_tens,
                DUT.hours_ones,
                DUT.minutes_tens,
                DUT.minutes_ones,
                DUT.seconds / 10,
                DUT.seconds % 10
            );
        end
    endtask

    //====================================================
    // 6. CHECK TIME
    //====================================================

    task check_time;

        input [3:0] ht;
        input [3:0] ho;
        input [3:0] mt;
        input [3:0] mo;
        input [5:0] sec;

        begin

            if (
                DUT.hours_tens !== ht ||
                DUT.hours_ones !== ho ||
                DUT.minutes_tens !== mt ||
                DUT.minutes_ones !== mo ||
                DUT.seconds !== sec
            ) begin

                $display("FAIL: TIME CHECK");
                display_time;
                errors = errors + 1;

            end
            else begin

                $display("PASS: TIME CHECK");
                display_time;

            end

        end
    endtask

    //====================================================
    // 7. LOAD TEST TIME
    // Simulation-only register initialization
    //====================================================

    task load_time;

        input [3:0] ht;
        input [3:0] ho;
        input [3:0] mt;
        input [3:0] mo;
        input [5:0] sec;

        begin

            reset = 1;

            repeat (2) @(posedge CLK100MHZ);

            @(negedge CLK100MHZ);

            reset = 0;

            DUT.hours_tens = ht;
            DUT.hours_ones = ho;
            DUT.minutes_tens = mt;
            DUT.minutes_ones = mo;
            DUT.seconds = sec;

            DUT.clock_count = 3;
            DUT.one_sec_tick = 0;

        end
    endtask

    //====================================================
    // 8. GENERATE ONE SECOND TICK
    //====================================================

    task tick_once;
        begin
            @(posedge CLK100MHZ);
            #1;
            @(posedge CLK100MHZ);
            #1;
        end
    endtask

    //====================================================
    // 9. CHECK DISPLAY DIGIT
    //====================================================

    task check_digit;

        input [2:0] selected_digit;
        input [3:0] expected_value;
        input [7:0] expected_an;

        begin

            wait (DUT.digit_select == selected_digit);

            #1;

            if (
                an !== expected_an ||
                seg !== expected_segment(expected_value) ||
                dp !== 1'b1
            ) begin

                $display(
                    "FAIL: DISPLAY DIGIT %0d",
                    selected_digit
                );

                $display(
                    "AN=%b SEG=%b DP=%b",
                    an, seg, dp
                );

                errors = errors + 1;

            end
            else begin

                $display(
                    "PASS: DISPLAY DIGIT %0d VALUE=%0d",
                    selected_digit,
                    expected_value
                );

            end

        end
    endtask

    //====================================================
    // 10. MAIN TEST SEQUENCE
    //====================================================

    initial begin

        errors = 0;
        reset = 1;

        $display("==================================");
        $display(" SIX DIGIT DIGITAL CLOCK TEST");
        $display(" NEXYS A7-100T");
        $display("==================================");

        // TEST 1: RESET

        repeat (2) @(posedge CLK100MHZ);
        #1;

        check_time(0,0,0,0,0);

        // TEST 2: SECONDS INCREMENT

        load_time(0,0,0,0,0);
        tick_once;

        check_time(0,0,0,0,1);

        // TEST 3: SECONDS 58 TO 59

        load_time(0,0,0,0,58);
        tick_once;

        check_time(0,0,0,0,59);

        // TEST 4: SECONDS 59 TO 00
        // MINUTES 00 TO 01

        load_time(0,0,0,0,59);
        tick_once;

        check_time(0,0,0,1,0);

        // TEST 5: MINUTES 09 TO 10

        load_time(0,0,0,9,59);
        tick_once;

        check_time(0,0,1,0,0);

        // TEST 6: HOURS 09 TO 10

        load_time(0,9,5,9,59);
        tick_once;

        check_time(1,0,0,0,0);

        // TEST 7: 23:59:59 TO 00:00:00

        load_time(2,3,5,9,59);
        tick_once;

        check_time(0,0,0,0,0);

        // TEST 8: DISPLAY TEST
        // Load 12:35:48

        load_time(1,2,3,5,48);

        // AN0 = Seconds ones = 8
        check_digit(3'd0,4'd8,8'b11111110);

        // AN1 = Seconds tens = 4
        check_digit(3'd1,4'd4,8'b11111101);

        // AN2 = Minutes ones = 5
        check_digit(3'd2,4'd5,8'b11111011);

        // AN3 = Minutes tens = 3
        check_digit(3'd3,4'd3,8'b11110111);

        // AN4 = Hours ones = 2
        check_digit(3'd4,4'd2,8'b11101111);

        // AN5 = Hours tens = 1
        check_digit(3'd5,4'd1,8'b11011111);

        // TEST 9: UNUSED ANODES OFF

        if (an[7:6] !== 2'b11) begin
            $display("FAIL: UNUSED ANODES");
            errors = errors + 1;
        end
        else begin
            $display("PASS: UNUSED ANODES OFF");
        end

        // TEST 10: DECIMAL POINT OFF

        if (dp !== 1'b1) begin
            $display("FAIL: DECIMAL POINT");
            errors = errors + 1;
        end
        else begin
            $display("PASS: DECIMAL POINT OFF");
        end

        //================================================
        // FINAL REPORT
        //================================================

        $display("");
        $display("==================================");

        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("TESTS FAILED: %0d", errors);

        $display("==================================");

        $finish;

    end

    //====================================================
    // 11. SIMULATION TIMEOUT
    //====================================================

    initial begin
        #100000;
        $display("SIMULATION TIMEOUT");
        $finish;
    end

endmodule
