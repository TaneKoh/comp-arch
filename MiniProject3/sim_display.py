"""Reads ws2812b_commands.csv and displays the LED states for each frame
as an 8x8 grid with colors matching what would appear on the physical LEDs."""

import pandas as pd
import matplotlib.pyplot as plt
import numpy as np

df = pd.read_csv('ws2812b_commands.csv')
frames = df['frame'].unique()
fig, axes = plt.subplots(1, len(frames), figsize=(6*len(frames), 6))

if len(frames) == 1:
    axes = [axes]

for idx, frame in enumerate(frames):
    frame_data = df[df['frame'] == frame].sort_values('pixel_index')
    grid = np.zeros((8, 8, 3))
    
    for _, row in frame_data.iterrows():
        pixel_idx = int(row['pixel_index'])
        
        y = pixel_idx // 8
        x = pixel_idx % 8
        
        r = row['red'] / 255.0
        g = row['green'] / 255.0
        b = row['blue'] / 255.0
        
        grid[y, x] = [r, g, b]
    
    axes[idx].imshow(grid, interpolation='nearest')
    axes[idx].set_title(f'Frame {frame}', fontsize=14, fontweight='bold')
    axes[idx].axis('off')

    for i in range(9):
        axes[idx].axhline(i - 0.5, color='gray', linewidth=0.5)
        axes[idx].axvline(i - 0.5, color='gray', linewidth=0.5)
    
    alive_count = np.sum(np.any(grid > 0, axis=2))
    axes[idx].text(0.5, -0.1, f'{int(alive_count)} alive cells', 
                   transform=axes[idx].transAxes, 
                   ha='center', fontsize=10)

plt.suptitle('Game of Life - LED Pattern Visualization', fontsize=16, fontweight='bold')
plt.tight_layout()
plt.savefig('led_patterns.png', dpi=150, bbox_inches='tight')
plt.show()