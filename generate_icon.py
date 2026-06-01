#!/usr/bin/env python3
"""
Simple script to generate a Chalo Chaly app icon
This creates a blue circular icon with a car symbol
"""

try:
    from PIL import Image, ImageDraw, ImageFont
    import os
    
    # Create a 1024x1024 icon (standard size)
    size = 1024
    img = Image.new('RGB', (size, size), color='white')
    draw = ImageDraw.Draw(img)
    
    # Draw blue gradient circle
    center = size // 2
    radius = int(size * 0.45)
    
    # Draw outer circle (blue)
    draw.ellipse(
        [center - radius, center - radius, center + radius, center + radius],
        fill='#1E88E5',
        outline='#1565C0',
        width=10
    )
    
    # Draw inner circle (lighter blue)
    inner_radius = int(radius * 0.7)
    draw.ellipse(
        [center - inner_radius, center - inner_radius, 
         center + inner_radius, center + inner_radius],
        fill='#42A5F5',
        outline='#1E88E5',
        width=8
    )
    
    # Draw car icon (simplified)
    car_width = int(radius * 1.2)
    car_height = int(radius * 0.6)
    car_x = center - car_width // 2
    car_y = center - car_height // 2
    
    # Car body
    draw.rounded_rectangle(
        [car_x, car_y, car_x + car_width, car_y + car_height],
        radius=20,
        fill='white',
        outline='#1565C0',
        width=6
    )
    
    # Car windows
    window_width = car_width // 3
    window_height = car_height // 2
    window_y = car_y + 10
    
    # Left window
    draw.rounded_rectangle(
        [car_x + 20, window_y, car_x + 20 + window_width, window_y + window_height],
        radius=10,
        fill='#E3F2FD',
        outline='#1565C0',
        width=4
    )
    
    # Right window
    draw.rounded_rectangle(
        [car_x + car_width - 20 - window_width, window_y, 
         car_x + car_width - 20, window_y + window_height],
        radius=10,
        fill='#E3F2FD',
        outline='#1565C0',
        width=4
    )
    
    # Wheels
    wheel_radius = int(car_height * 0.3)
    wheel_y = car_y + car_height - 10
    
    # Left wheel
    draw.ellipse(
        [car_x + 40 - wheel_radius, wheel_y - wheel_radius,
         car_x + 40 + wheel_radius, wheel_y + wheel_radius],
        fill='#424242',
        outline='#212121',
        width=4
    )
    
    # Right wheel
    draw.ellipse(
        [car_x + car_width - 40 - wheel_radius, wheel_y - wheel_radius,
         car_x + car_width - 40 + wheel_radius, wheel_y + wheel_radius],
        fill='#424242',
        outline='#212121',
        width=4
    )
    
    # Save the icon
    output_path = 'assets/images/chalo_chaly_logo.png'
    os.makedirs(os.path.dirname(output_path), exist_ok=True)
    img.save(output_path, 'PNG', quality=100)
    
    print(f'✓ Icon created successfully: {output_path}')
    print('✓ Size: 1024x1024 pixels')
    print('\nNext steps:')
    print('1. Run: flutter pub get')
    print('2. Run: flutter pub run flutter_launcher_icons')
    print('3. Rebuild your app')
    
except ImportError:
    print('Error: PIL (Pillow) not installed')
    print('Install it with: pip install Pillow')
    print('\nAlternatively, you can:')
    print('1. Create your own icon image (1024x1024 PNG)')
    print('2. Save it as: assets/images/chalo_chaly_logo.png')
    print('3. Run: flutter pub run flutter_launcher_icons')
