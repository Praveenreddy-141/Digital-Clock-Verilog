
`timescale 1ns / 1ps

//============================================================
// PROJECT : SIX DIGIT FPGA DIGITAL CLOCK
// BOARD   : DIGILENT NEXYS A7-100T
// FPGA    : XC7A100T-CSG324-1
// CLOCK   : 100 MHz
// DISPLAY : SIX DIGITS OF EIGHT
// FORMAT  : HH:MM:SS (24-HOUR)
//============================================================

module digital_clock_top #(
    parameter integer CLK_DIV  = 100_000_000,
    parameter integer SCAN_DIV = 100_000
)(
    input wire CLK100MHZ,
    input wire reset,

    output reg [6:0] seg,
    output wire dp,
    output reg [7:0] an
);

    //========================================================
    // COUNTER WIDTHS
    //========================================================

    localparam integer CLK_WIDTH =
        (CLK_DIV <= 1) ? 1 : $clog2(CLK_DIV);

    localparam integer SCAN_WIDTH =
        (SCAN_DIV <= 1) ? 1 : $clog2(SCAN_DIV);

    //========================================================
    // INTERNAL REGISTERS
    //========================================================

    reg [CLK_WIDTH-1:0] clock_count;
    reg [SCAN_WIDTH-1:0] scan_count;

    reg one_sec_tick;

    reg [5:0] seconds;

    reg [3:0] minutes_ones;
    reg [3:0] minutes_tens;

    reg [3:0] hours_ones;
    reg [3:0] hours_tens;

    reg [2:0] digit_select;
    reg [3:0] digit_value;

    //========================================================
    // DECIMAL POINT OFF
    //========================================================

    assign dp = 1'b1;

    //========================================================
    // MODULE 1: CLOCK DIVIDER
    // 100 MHz TO 1 Hz
    //========================================================

    always @(posedge CLK100MHZ) begin

        if (reset) begin
            clock_count <= 0;
            one_sec_tick <= 0;
        end

        else if (clock_count == CLK_DIV - 1) begin
            clock_count <= 0;
            one_sec_tick <= 1'b1;
        end

        else begin
            clock_count <= clock_count + 1'b1;
            one_sec_tick <= 1'b0;
        end

    end

    //========================================================
    // MODULE 2: TIME COUNTER
    // HH:MM:SS
    //========================================================

    always @(posedge CLK100MHZ) begin

        if (reset) begin

            seconds      <= 0;

            minutes_ones <= 0;
            minutes_tens <= 0;

            hours_ones   <= 0;
            hours_tens   <= 0;

        end

        else if (one_sec_tick) begin

            // SECONDS

            if (seconds == 59) begin

                seconds <= 0;

                // MINUTES ONES

                if (minutes_ones == 9) begin

                    minutes_ones <= 0;

                    // MINUTES TENS

                    if (minutes_tens == 5) begin

                        minutes_tens <= 0;

                        // HOURS: 23 TO 00

                        if ((hours_tens == 2) &&
                            (hours_ones == 3)) begin

                            hours_tens <= 0;
                            hours_ones <= 0;

                        end

                        // HOURS ONES: 9 TO 0

                        else if (hours_ones == 9) begin

                            hours_ones <= 0;
                            hours_tens <= hours_tens + 1'b1;

                        end

                        else begin

                            hours_ones <= hours_ones + 1'b1;

                        end

                    end

                    else begin

                        minutes_tens <= minutes_tens + 1'b1;

                    end

                end

                else begin

                    minutes_ones <= minutes_ones + 1'b1;

                end

            end

            else begin

                seconds <= seconds + 1'b1;

            end

        end

    end

    //========================================================
    // MODULE 3: SEVEN SEGMENT DECODER
    // COMMON ANODE - ACTIVE LOW
    // seg[6:0] = g,f,e,d,c,b,a
    //========================================================

    function [6:0] seven_segment;

        input [3:0] bcd;

        begin

            case (bcd)

                4'd0: seven_segment = 7'b1000000;
                4'd1: seven_segment = 7'b1111001;
                4'd2: seven_segment = 7'b0100100;
                4'd3: seven_segment = 7'b0110000;
                4'd4: seven_segment = 7'b0011001;
                4'd5: seven_segment = 7'b0010010;
                4'd6: seven_segment = 7'b0000010;
                4'd7: seven_segment = 7'b1111000;
                4'd8: seven_segment = 7'b0000000;
                4'd9: seven_segment = 7'b0010000;

                default: seven_segment = 7'b1111111;

            endcase

        end

    endfunction

    //========================================================
    // MODULE 4: DISPLAY SCANNING COUNTER
    // SIX DIGITS
    //========================================================

    always @(posedge CLK100MHZ) begin

        if (reset) begin

            scan_count <= 0;
            digit_select <= 0;

        end

        else if (scan_count == SCAN_DIV - 1) begin

            scan_count <= 0;

            if (digit_select == 5)
                digit_select <= 0;
            else
                digit_select <= digit_select + 1'b1;

        end

        else begin

            scan_count <= scan_count + 1'b1;

        end

    end

    //========================================================
    // MODULE 5: SIX DIGIT MULTIPLEXER
    //
    // AN0 = SECONDS ONES
    // AN1 = SECONDS TENS
    // AN2 = MINUTES ONES
    // AN3 = MINUTES TENS
    // AN4 = HOURS ONES
    // AN5 = HOURS TENS
    // AN6, AN7 = OFF
    //========================================================

    always @(*) begin

        an = 8'b11111111;
        digit_value = 4'd0;

        case (digit_select)

            3'd0: begin
                an = 8'b11111110;
                digit_value = seconds % 10;
            end

            3'd1: begin
                an = 8'b11111101;
                digit_value = seconds / 10;
            end

            3'd2: begin
                an = 8'b11111011;
                digit_value = minutes_ones;
            end

            3'd3: begin
                an = 8'b11110111;
                digit_value = minutes_tens;
            end

            3'd4: begin
                an = 8'b11101111;
                digit_value = hours_ones;
            end

            3'd5: begin
                an = 8'b11011111;
                digit_value = hours_tens;
            end

            default: begin
                an = 8'b11111111;
                digit_value = 4'd0;
            end

        endcase

    end

    //========================================================
    // MODULE 6: SEVEN SEGMENT OUTPUT
    //========================================================

    always @(*) begin

        seg = seven_segment(digit_value);

    end

endmodule
