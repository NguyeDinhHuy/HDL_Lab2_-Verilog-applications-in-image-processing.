import cv2

# Đọc ảnh và chuyển sang RGB
img = cv2.imread('baitap2_anhgoc.jpg')
img_rgb = cv2.cvtColor(img, cv2.COLOR_BGR2RGB)

height, width, _ = img_rgb.shape

# Ghi dữ liệu pixel dưới dạng HEX vào file text cho Verilog Testbench đọc
with open('image_data_rgb.txt', 'w') as f:
    for y in range(height):
        for x in range(width):
            r, g, b = img_rgb[y, x]
            # Gộp R, G, B thành chuỗi Hex 24-bit (R_G_B) để nạp vào testbench
            f.write(f"{r:02X}{g:02X}{b:02X}\n")

print("Đã tạo xong file image_data_rgb.txt để nạp vào Verilog Testbench!")