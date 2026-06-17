`timescale 1ns / 1ps

module tb_RGB_top;

    parameter WIDTH  = 2048;
    parameter HEIGHT = 1365;
    parameter TOTAL_PIXELS = WIDTH * HEIGHT;

    reg clk;
    reg rst_n;
    reg [7:0] R;
    reg [7:0] G;
    reg [7:0] B;
    reg signed [7:0] brightness;
    
    wire [7:0] gray_out;
    wire valid_out;

    reg [23:0] image_memory [0:TOTAL_PIXELS-1]; 
    integer i, file_out;
    reg [23:0] current_pixel;

    RGB_top dut (
        .clk(clk),
        .rst_n(rst_n),
        .R(R),
        .G(G),
        .B(B),
        .brightness(brightness),
        .gray_out(gray_out),
        .valid_out(valid_out)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0;
        rst_n = 0;
        R = 0; G = 0; B = 0;
        brightness = 8'sd20; 
        
        file_out = $fopen("gray_output_hex.txt", "w");
        if (file_out == 0) begin
            $display("Lỗi: Không thể tạo file gray_output_hex.txt!");
            $finish;
        end

        $readmemh("image_data_rgb.txt", image_memory);

        #20;
        rst_n = 1; 
        #10;

        $display("--- Bat dau truyen %0d pixels vao mach ---", TOTAL_PIXELS);
        
        for (i = 0; i < TOTAL_PIXELS; i = i + 1) begin
            current_pixel = image_memory[i];
            
            R = current_pixel[23:16];
            G = current_pixel[15:8];
            B = current_pixel[7:0];
            
            @(posedge clk); 
        end

        repeat(10) @(posedge clk);

        $fclose(file_out);
        $display("--- Mo phong hoan tat! Luu file gray_output_hex.txt thanh cong ---");
        $finish;
    end

    always @(posedge clk) begin
        if (rst_n && valid_out) begin
            $fwrite(file_out, "%02X\n", gray_out);
        end
    end

endmodule