// Nama : Fito Meindita Hasan
// NIM  : 101032400099
// File : tb_mac_unit.v (Self-checking testbench untuk mac_unit)

`timescale 1ns/1ps

module tb_mac_unit;

    reg                clk;
    reg                rst_n;
    reg                clr_acc;
    reg                en;
    reg  [7:0]         a;
    reg  signed [7:0]  w;
    reg  signed [31:0] bias;
    wire signed [31:0] acc;

    integer pass_count;
    integer fail_count;

    // Instansiasi modul yang diuji
    mac_unit uut (
        .clk     (clk),
        .rst_n   (rst_n),
        .clr_acc (clr_acc),
        .en      (en),
        .a       (a),
        .w       (w),
        .bias    (bias),
        .acc     (acc)
    );

    // Pembangkit clock 50 MHz (periode 20 ns)
    initial clk = 1'b0;
    always #10 clk = ~clk;

    // Prosedur pengecekan otomatis (pakai === agar nilai X/Z ikut tertangkap)
    task check_acc;
        input signed [31:0] expected;
        input [127:0] test_name;
        begin
            if (acc === expected) begin
                $display("[PASS] %0s | acc = %0d (expected = %0d)", test_name, acc, expected);
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] %0s | acc = %0d (expected = %0d)", test_name, acc, expected);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin
        pass_count = 0;
        fail_count = 0;
        rst_n      = 1'b0;
        clr_acc    = 1'b0;
        en         = 1'b0;
        a          = 8'd0;
        w          = 8'sd0;
        bias       = 32'sd0;

        $display("=== MULAI SIMULASI MAC_UNIT (Fito Meindita Hasan) ===");

        // 1. Uji Reset
        @(posedge clk); #1;
        check_acc(32'sd0, "Reset awal");

        // Lepas reset
        rst_n = 1'b1;

        // 2. Uji Muat Bias (clr_acc)
        bias    = 32'sd100;
        clr_acc = 1'b1;
        @(posedge clk); #1;
        clr_acc = 1'b0;
        check_acc(32'sd100, "Load bias 100");

        // 3. Uji Operasi Dasar: 100 + (10 * 5) = 150
        en = 1'b1;
        a  = 8'd10;
        w  = 8'sd5;
        @(posedge clk); #1;
        check_acc(32'sd150, "10 * 5");

        // 4. Uji Bobot Negatif: 150 + (20 * -3) = 90
        a = 8'd20;
        w = -8'sd3;
        @(posedge clk); #1;
        check_acc(32'sd90, "20 * -3");

        // 5. Uji Edge Case: a = 255, w = 127 (90 + 32385 = 32475)
        a = 8'd255;
        w = 8'sd127;
        @(posedge clk); #1;
        check_acc(32'sd32475, "Max pos (255*127)");

        // 6. Uji Edge Case: a = 255, w = -128 (32475 - 32640 = -165)
        a = 8'd255;
        w = -8'sd128;
        @(posedge clk); #1;
        check_acc(-32'sd165, "Max neg (255*-128)");

        // 7. Uji Hold saat en = 0
        en = 1'b0;
        a  = 8'd50;
        w  = 8'sd50;
        @(posedge clk); #1;
        check_acc(-32'sd165, "Hold (en=0)");

        // 8. Uji Reset di tengah jalan
        rst_n = 1'b0;
        @(posedge clk); #1;
        check_acc(32'sd0, "Reset ulang");

        $display("=== SELESAI: %0d PASS, %0d FAIL ===", pass_count, fail_count);
        $stop;
    end

endmodule