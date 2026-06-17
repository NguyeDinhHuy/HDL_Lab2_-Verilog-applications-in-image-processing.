from PIL import Image

# Đường dẫn tới tệp mã hex và tệp ảnh đầu ra
file_path = "output_image.txt"
output_path = "reconstructed_image.jpg"

print("Đang đọc và xử lý dữ liệu hex...")
with open(file_path, "r", encoding="utf-8") as f:
    # Đọc dữ liệu và tách các chuỗi theo khoảng trắng
    tokens = f.read().split()

# Lọc và chuyển đổi các cặp ký tự hex hợp lệ thành số nguyên
hex_bytes = []
for t in tokens:
    if len(t) == 2 and all(c in "0123456789abcdefABCDEF" for c in t):
        hex_bytes.append(int(t, 16))

# Định dạng kích thước ảnh theo yêu cầu của bạn
width = 430
height = 554
total_pixels = width * height

# Kiểm tra lượng dữ liệu tìm thấy
print(f"Tìm thấy {len(hex_bytes)} pixel hợp lệ.")

if len(hex_bytes) >= total_pixels:
    # Lấy đủ số lượng pixel tương ứng với kích thước ảnh
    pixel_data = bytes(hex_bytes[:total_pixels])
    
    # Tạo ảnh với chế độ 'L' (8-bit grayscale - ảnh xám)
    img = Image.frombytes("L", (width, height), pixel_data)
    img.save(output_path)
    print(f"Chuyển đổi thành công! Ảnh đã được lưu tại: {output_path}")
else:
    print(f"Thất bại: Thiếu dữ liệu. Ảnh cần {total_pixels} pixel nhưng tệp chỉ có {len(hex_bytes)} pixel.")