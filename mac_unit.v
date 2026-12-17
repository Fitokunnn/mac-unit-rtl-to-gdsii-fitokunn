// Nama : Fito Meindita Hasan
// NIM  : 101032400099
// Modul: mac_unit (Unit Multiply-Accumulate serial untuk CNN INT8)

`default_nettype none

module mac_unit (
    input  wire               clk,
    input  wire               rst_n,
    input  wire               clr_acc,
    input  wire               en,
    input  wire [7:0]         a,        // Aktivasi uint8 (0..255)
    input  wire signed [7:0]  w,        // Bobot int8 (-128..127)
    input  wire signed [31:0] bias,     // Nilai awal akumulator (bias int32)
    output reg  signed [31:0] acc       // Akumulator int32
);

    wire signed [8:0]  a_signed;
    wire signed [16:0] prod;

    // Perluas uint8 menjadi 9-bit bertanda sebelum dikalikan int8
    assign a_signed = {1'b0, a};
    assign prod     = a_signed * w;

    // Reset sinkron aktif-rendah
    always @(posedge clk) begin
        if (!rst_n) begin
            acc <= 32'sd0;
        end else if (clr_acc) begin
            acc <= bias;
        end else if (en) begin
            acc <= acc + {{15{prod[16]}}, prod};
        end
    end

endmodule

`default_nettype wire