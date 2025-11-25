`timescale 1ns / 1ps
//////////////////////////////////////////////////////////////////////////////////
// Company: 
// Engineer: 
// 
// Create Date: 11/24/2025 08:20:07 PM
// Design Name: 
// Module Name: div_tb
// Project Name: 
// Target Devices: 
// Tool Versions: 
// Description: 
// 
// Dependencies: 
// 
// Revision:
// Revision 0.01 - File Created
// Additional Comments:
// 
//////////////////////////////////////////////////////////////////////////////////


module div_tb;
// 1. Tín hiệu
    reg clk;
    reg rst;
    reg stall;
    reg is_signed; // Control signal: 1=Signed, 0=Unsigned
    reg signed [31:0] i_dividend; // Khai báo 'signed' để dễ gán số âm trong testbench
    reg signed [31:0] i_divisor;
    wire signed [31:0] o_remainder;
    wire signed [31:0] o_quotient;

    // 2. Kết nối DUT (Device Under Test)
    DividerPipelined uut (
        .clk(clk), 
        .rst(rst), 
        .stall(stall), 
        .is_signed(is_signed),
        .i_dividend(i_dividend), 
        .i_divisor(i_divisor), 
        .o_remainder(o_remainder), 
        .o_quotient(o_quotient)
    );

    // 3. Tạo Clock (10ns)
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // 4. Biến hỗ trợ theo dõi
    integer cycle = 0;
    always @(posedge clk) cycle = cycle + 1;

    // 5. Stimulus (Kịch bản kiểm tra)
    initial begin
        // Khởi tạo
        rst = 1; stall = 0; is_signed = 0; i_dividend = 0; i_divisor = 1;
        
        #20; // Reset xong
        rst = 0;

        // --- TEST CASE 1: UNSIGNED Division ---
        // 100 / 10 = 10
        @(posedge clk);
        is_signed = 0; i_dividend = 978; i_divisor = 12;

        // --- TEST CASE 2: SIGNED (+ / +) ---
        // 50 / 5 = 10
        @(posedge clk);
        is_signed = 1; i_dividend = 45; i_divisor = 5;

        // --- TEST CASE 3: SIGNED (- / +) ---
        // -50 / 5 = -10 (Dư 0)
        @(posedge clk);
        is_signed = 1; i_dividend = -123; i_divisor = 5;

        // --- TEST CASE 4: SIGNED (+ / -) ---
        // 50 / -5 = -10 (Dư 0)
        @(posedge clk);
        is_signed = 1; i_dividend = 11111; i_divisor = -5;

        // --- TEST CASE 5: SIGNED (- / -) ---
        // -50 / -5 = 10 (Dư 0)
        @(posedge clk);
        is_signed = 1; i_dividend = -503; i_divisor = -51;

        // --- TEST CASE 6: SIGNED Remainder Check (- / +) ---
        // -7 / 3 = -2 (Dư -1) -> Dư cùng dấu với số bị chia (-7)
        @(posedge clk);
        is_signed = 1; i_dividend = -72; i_divisor = 13;

        // --- TEST CASE 7: SIGNED Remainder Check (+ / -) ---
        // 7 / -3 = -2 (Dư 1) -> Dư cùng dấu với số bị chia (7)
        @(posedge clk);
        is_signed = 1; i_dividend = 756; i_divisor = -31;

        // Dừng nạp input
        @(posedge clk);
        i_dividend = 0; i_divisor = 1; is_signed = 0;
        
        #150; // Chờ pipeline xả hết dữ liệu
        $finish;
    end

    // 6. Monitor Output
    // Do pipeline trễ 8 chu kỳ (80ns), ta in kết quả khi nó xuất hiện
    initial begin
        // Đợi đến khi dữ liệu đầu tiên (Test Case 1) ra khỏi pipeline
        // Test Case 1 nạp lúc 25ns -> Ra lúc 25 + 80 = 105ns
        #105; 
        
        $display("-------------------------------------------------------------");
        $display("Time\t| Output Result (Quotient, Remainder)");
        $display("-------------------------------------------------------------");
        
        // Loop để in kết quả liên tục
        forever begin
            @(posedge clk);
            #1; // Delay nhỏ để lấy giá trị ổn định sau cạnh lên
            if (o_quotient !== 0 || o_remainder !== 0 || cycle > 8) begin
               $display("%0t\t| Q = %d, \tR = %d", $time, o_quotient, o_remainder);
            end
        end
    end
endmodule
