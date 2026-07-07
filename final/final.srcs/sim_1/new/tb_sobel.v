// *************************************************************************************
// Project Name    : tb_sobel
// Description     : Deterministic Sobel core simulation for report waveforms
//                   Stimulus phases:
//                   1. reset and idle
//                   2. low-gray rows to fill line buffer
//                   3. vertical step edge image rows
//                   4. gray ramp
// *************************************************************************************
`timescale 1ns/1ps

module tb_sobel;

    localparam DATA_WIDTH = 8;
    localparam IMG_WIDTH  = 100;
    localparam THRESHOLD  = 8'd35;

    reg                    clk;
    reg                    rst_n;
    reg  [DATA_WIDTH-1:0]  data;
    reg                    valid;
    wire [DATA_WIDTH-1:0]  data_out;
    wire                   data_out_valid;

    integer x;
    integer y;
    integer pass_cnt;
    integer fail_cnt;
    integer edge_cnt;

    always #20 clk = ~clk; // 25MHz

    task drive_pixel;
        input [DATA_WIDTH-1:0] pixel;
        begin
            @(negedge clk);
            data  = pixel;
            valid = 1'b1;
            @(negedge clk);
            valid = 1'b0;
            data  = {DATA_WIDTH{1'b0}};
        end
    endtask

    task drive_idle;
        input integer cycles;
        integer k;
        begin
            for (k = 0; k < cycles; k = k + 1) begin
                @(negedge clk);
                valid = 1'b0;
                data  = {DATA_WIDTH{1'b0}};
            end
        end
    endtask

    initial begin
        clk      = 1'b0;
        rst_n    = 1'b1;
        data     = {DATA_WIDTH{1'b0}};
        valid    = 1'b0;
        pass_cnt = 0;
        fail_cnt = 0;
        edge_cnt = 0;

        $dumpfile("D:/xilinx/final/waveforms/tb_sobel_core.vcd");
        $dumpvars(0, tb_sobel);

        // Reset pulse.
        drive_idle(3);
        rst_n = 1'b0;
        drive_idle(4);
        rst_n = 1'b1;
        drive_idle(4);

        // Phase 1: fill line buffer with a stable dark field.
        for (y = 0; y < 3; y = y + 1) begin
            for (x = 0; x < IMG_WIDTH; x = x + 1) begin
                drive_pixel(8'd16);
            end
        end

        // Phase 2: vertical step edge, left side dark and right side bright.
        for (y = 0; y < 6; y = y + 1) begin
            for (x = 0; x < IMG_WIDTH; x = x + 1) begin
                if (x < IMG_WIDTH/2)
                    drive_pixel(8'd16);
                else
                    drive_pixel(8'd220);
            end
        end

        // Phase 3: ramp values to exercise threshold comparison over time.
        for (x = 0; x < 128; x = x + 1) begin
            drive_pixel(x[7:0]);
        end

        drive_idle(20);

        $display("===== Sobel simulation complete =====");
        $display("Valid output samples: %0d", pass_cnt + fail_cnt);
        $display("Binary-output pass count: %0d", pass_cnt);
        $display("Binary-output fail count: %0d", fail_cnt);
        $display("Detected edge samples (data_out == 0): %0d", edge_cnt);

        if (fail_cnt == 0 && edge_cnt > 0)
            $display("RESULT: PASS");
        else
            $display("RESULT: CHECK WAVEFORM");

        $finish;
    end

    sobel_core
    #(
        .DATA_WIDTH(DATA_WIDTH)
    ) u_sobel_core (
        .clk            (clk),
        .rst_n          (rst_n),
        .data_in        (data),
        .data_in_valid  (valid),
        .threshold      (THRESHOLD),
        .data_out       (data_out),
        .data_out_valid (data_out_valid)
    );

    always @(posedge clk) begin
        if (!rst_n) begin
            pass_cnt <= 0;
            fail_cnt <= 0;
            edge_cnt <= 0;
        end
        else if (data_out_valid) begin
            if (data_out == 8'd0 || data_out == 8'd255)
                pass_cnt <= pass_cnt + 1;
            else
                fail_cnt <= fail_cnt + 1;

            if (data_out == 8'd0)
                edge_cnt <= edge_cnt + 1;
        end
    end

endmodule
