import sys
try:
    from PIL import Image
except ImportError:
    print("PIL not installed")
    sys.exit(1)

def rgb_to_hex(rgb):
    return '#{:02x}{:02x}{:02x}'.format(rgb[0], rgb[1], rgb[2])

try:
    img = Image.open('assets/images/logo.png')
    img = img.convert('RGB')
    img = img.resize((50, 50))
    colors = img.getcolors(50*50)
    colors.sort(key=lambda x: x[0], reverse=True)
    
    print("Dominant colors:")
    for count, rgb in colors[:5]:
        print(f"{rgb_to_hex(rgb)} (Count: {count})")
except Exception as e:
    print(f"Error: {e}")
