module top #(
    parameter W = 430, 
    parameter H = 554 
)(
    input  wire       clk,
    input  wire       rst,        
    input  wire [7:0] pixel_in,   
    output reg  [7:0] pixel_out,  
    output reg        valid_out,  
    output reg        done        
);

    reg [9:0] col_cnt; 
    reg [9:0] row_cnt;
    reg       in_done; 

    always @(posedge clk or negedge rst) begin
        if (!rst) begin
            col_cnt <= 10'd0;
            row_cnt <= 10'd0;
            in_done <= 1'b0;
        end else if (!in_done) begin 
            if (row_cnt == H - 1 && col_cnt == W - 1) begin
                in_done <= 1'b1;
            end
            
            if (col_cnt == W - 1) begin
                col_cnt <= 10'd0;
                if (row_cnt == H - 1)
                    row_cnt <= 10'd0;
                else
                    row_cnt <= row_cnt + 1'b1;
            end else begin
                col_cnt <= col_cnt + 1'b1;
            end
        end
    end

    reg [7:0] line_buf_1 [0:W-1];
    reg [7:0] line_buf_2 [0:W-1];
    
    wire [7:0] lb1_out = line_buf_1[col_cnt]; 
    wire [7:0] lb2_out = line_buf_2[col_cnt];

    always @(posedge clk) begin
        if (!in_done) begin 
            line_buf_1[col_cnt] <= pixel_in;
            line_buf_2[col_cnt] <= lb1_out;   
        end
    end

    reg [7:0] p11, p12, p13;
    reg [7:0] p21, p22, p23; 
    reg [7:0] p31, p32, p33;

    always @(posedge clk or negedge rst) begin
        if (!rst) begin
            p11 <= 0; p12 <= 0; p13 <= 0;
            p21 <= 0; p22 <= 0; p23 <= 0;
            p31 <= 0; p32 <= 0; p33 <= 0;
        end else if (!in_done) begin 
            p11 <= p12; p12 <= p13; p13 <= lb2_out; 
            p21 <= p22; p22 <= p23; p23 <= lb1_out; 
            p31 <= p32; p32 <= p33; p33 <= pixel_in;
        end
    end

    wire [7:0] median_result;
    sort_3x3 core_inst (
        .a0(p11), .b0(p12), .c0(p13),
        .a1(p21), .b1(p22), .c1(p23),
        .a2(p31), .b2(p32), .c2(p33),
        .med_final(median_result)
    );

    reg       out_active;
    reg [9:0] out_col;
    reg [9:0] out_row;

    always @(posedge clk or negedge rst) begin
        if (!rst) begin
            out_active <= 1'b0;
            out_col    <= 10'd0;
            out_row    <= 10'd0;
            done       <= 1'b0;
        end else begin
            if (row_cnt == 1 && col_cnt == 1) begin
                out_active <= 1'b1;
            end

            if (out_active) begin
                if (out_col == W - 1) begin
                    out_col <= 10'd0;
                    if (out_row == H - 1) begin
                        out_row    <= 10'd0;
                        out_active <= 1'b0;
                        done       <= 1'b1; 
                    end else begin
                        out_row <= out_row + 1'b1;
                    end
                end else begin
                    out_col <= out_col + 1'b1;
                end
            end
        end
    end

    wire is_border = (out_row == 10'd0) || (out_row == H - 1) ||
                     (out_col == 10'd0) || (out_col == W - 1);

    wire is_noise = (p22 <= 8'h0A) || (p22 >= 8'hF5);

    always @(posedge clk or negedge rst) begin
        if (!rst) begin
            pixel_out <= 8'd0;
            valid_out <= 1'b0;
        end else if (out_active) begin
            valid_out <= 1'b1;
            if (is_border) begin
                pixel_out <= 8'd0;
            end else if (is_noise) begin
                pixel_out <= median_result;
            end else begin
                pixel_out <= p22;
            end
        end else begin
            valid_out <= 1'b0;
            pixel_out <= 8'd0;
        end
    end

endmodule