module cmp_swap (
    input [7:0] a, b,
    output reg [7:0] min, max
);
    always @(*) begin
        if (a < b) begin
            min = a;
            max = b;
        end else begin
            min = b;
            max = a;
        end
    end
endmodule

module sort_3x1(
  input [7:0] a,b,c,
  output [7:0] min, max, med
  );
  wire [7:0]W0, W1, W2;
    cmp_swap g0( .a(a) , .b(b), .min(W0), .max(W1));
    cmp_swap g1( .a(W0) , .b(c), .min(min), .max(W2));
    cmp_swap g2( .a(W1), .b(W2), .min(med), .max(max));
endmodule

module sort_3x3(
  input [7:0] a0, b0, c0, a1, b1, c1, a2, b2, c2,
  output [7:0] med_final
  );
  wire [7:0] W0, W1, W2;
  wire [7:0] W3, W4, W5;
  wire [7:0] W6, W7, W8;
  // sort rows
    sort_3x1 g3( .a(a0), .b(b0), .c(c0), .min(W0), .med(W1), .max(W2));
    sort_3x1 g4( .a(a1), .b(b1), .c(c1), .min(W3), .med(W4), .max(W5));
    sort_3x1 g5( .a(a2), .b(b2), .c(c2), .min(W6), .med(W7), .max(W8));

    wire [7:0] min0, min1, min2;
    wire [7:0] med0, med1, med2;
    wire [7:0] max0, max1, max2;

    sort_3x1 g6( .a(W0), .b(W3), .c(W6), .min(min0), .med(med0), .max(max0));
    sort_3x1 g7( .a(W1), .b(W4), .c(W7), .min(min1), .med(med1), .max(max1));
    sort_3x1 g8( .a(W2), .b(W5), .c(W8), .min(min2), .med(med2), .max(max2));

    sort_3x1 g9( .a(max0), .b(med1), .c(min2), .min(), .med(med_final), .max());

endmodule 
     
