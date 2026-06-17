`timescale 1ns / 1ps

module tb_top();

    parameter W = 430;
    parameter H = 554;
    parameter TOTAL_PIXELS = W * H;

    reg clk;
    reg rst;
    reg [7:0] pixel_in;
    
    wire [7:0] pixel_out;
    wire valid_out;
    wire done;

    // Kh?i t?o module top
    top #(
        .W(W),
        .H(H)
    ) dut (
        .clk(clk),
        .rst(rst),
        .pixel_in(pixel_in),
        .pixel_out(pixel_out),
        .valid_out(valid_out),
        .done(done)
    );

    // B? nh? ?? l?u ?nh ??u vào ??c t? file Python
    reg [7:0] image_mem [0:TOTAL_PIXELS-1];
    integer out_file;
    integer i;
    reg [9:0] tb_out_col; // B? ??m c?t chuyên d?ng ?? ki?m soát ma tr?n ??u ra

    // T?o xung clock (chu k? 10ns)
    always #5 clk = ~clk;

    initial begin
        // ??c file text d?ng Hex do Python t?o ra vào b? nh? mô ph?ng
        $readmemh("image_hex.txt", image_mem);
        
        // M? file ?? chu?n b? ghi k?t qu?
        out_file = $fopen("output_image.txt", "w");
        
        // Kh?i t?o tín hi?u
        clk = 0;
        pixel_in = 0;
        rst = 0; 
        tb_out_col = 0;
        
        #20 rst = 1; // Nh? reset
        
        // B?t ??u b?m ?i?m ?nh vào module
        for (i = 0; i < TOTAL_PIXELS; i = i + 1) begin
            @(negedge clk); // N?p d? li?u ? s??n xu?ng ?? ?n ??nh tr??c s??n lên
            pixel_in = image_mem[i];
        end
    end

    // Logic theo dõi và ghi file k?t qu? theo c?u trúc ma tr?n (Cách 1)
    always @(posedge clk) begin
        if (valid_out) begin
            $fwrite(out_file, "%02X ", pixel_out); // Ghi ngang và cách nhau b?i kho?ng tr?ng
            
            if (tb_out_col == W - 1) begin
                $fwrite(out_file, "\n"); // H?t m?t hàng (W pixel) thì xu?ng dòng
                tb_out_col <= 10'd0;
            end else begin
                tb_out_col <= tb_out_col + 1'b1;
            end
        end
        
        if (done) begin
            $display("Mô ph?ng hoàn t?t! ?ã x? lý xong %d ?i?m ?nh.", TOTAL_PIXELS);
            $fclose(out_file);
            $finish; // K?t thúc mô ph?ng
        end
    end

endmodule