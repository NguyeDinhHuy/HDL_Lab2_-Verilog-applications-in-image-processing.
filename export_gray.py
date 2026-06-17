import numpy as np
import cv2

# Khai báo chuẩn kích thước cũ
width  = 2048
height = 1365
total_pixels = width * height

print("Đang đọc kết quả từ Verilog...")
with open('gray_output_hex.txt', 'r') as f:
    hex_data = f.read().splitlines()

# Chuyển Hex sang số thập phân
gray_pixels = [int(x, 16) for x in hex_data if x]

# Kiểm tra và bù byte nếu thiếu do trễ chu kỳ cuối
if len(gray_pixels) < total_pixels:
    gray_pixels += [0] * (total_pixels - len(gray_pixels))

# Cắt bớt nếu thừa và chuyển thành ma trận ảnh đúng kích thước ban đầu
img_array = np.array(gray_pixels[:total_pixels], dtype=np.uint8).reshape((height, width))

# Lưu thành file ảnh xám hoàn chỉnh
cv2.imwrite('result_grayscale.jpg', img_array)
print("Đã tạo thành công ảnh: result_grayscale.jpg!")