from PIL import Image

def convert_image_to_hex(image_path, output_txt_path, width=430, height=554):
    try:
        img = Image.open(image_path)
        img_gray = img.convert('L')
        img_resized = img_gray.resize((width, height))
        pixel_data = list(img_resized.getdata())
        
        with open(output_txt_path, 'w') as f:
            for r in range(height):
                row_pixels = pixel_data[r * width : (r + 1) * width]
                row_hex = [f"{pixel:02X}" for pixel in row_pixels]
                f.write(" ".join(row_hex) + "\n")
                
        print("--- CHUYỂN ĐỔI THÀNH CÔNG ---")
        print(f"Đã lưu file tại: {output_txt_path}")
        print(f"Cấu trúc file: {height} hàng, mỗi hàng chứa {width} mã Hex.")
        
    except FileNotFoundError:
        print(f"Lỗi: Không tìm thấy file '{image_path}'. Hãy kiểm tra lại đường dẫn.")
    except Exception as e:
        print(f"Đã xảy ra lỗi: {e}")

if __name__ == "__main__":
    convert_image_to_hex("baitap1_nhieu.jpg", "input_image.txt")