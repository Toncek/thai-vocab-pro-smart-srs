from rembg import remove
from PIL import Image
import os

input_path = '/tmp/file_attachments/Gemini_Generated_Image_vydthpvydthpvydt_last.png'
output_path = 'assets/icon.png'

os.makedirs('assets', exist_ok=True)

with open(input_path, 'rb') as i:
    with open(output_path, 'wb') as o:
        input_data = i.read()
        output_data = remove(input_data)
        o.write(output_data)

# Ensure it's square and properly sized
img = Image.open(output_path)

# Resize or pad if necessary to maintain square for app icons
width, height = img.size
max_dim = max(width, height)
if width != height:
    new_img = Image.new('RGBA', (max_dim, max_dim), (0, 0, 0, 0))
    new_img.paste(img, ((max_dim - width) // 2, (max_dim - height) // 2))
    img = new_img

img.save(output_path)
print(f"Saved background-removed and squared image to {output_path}")
