#!/usr/bin/env python3
"""
Generiert Teams-App-Icons im draw.io-inspirierten Stil (Diagramm-Motiv, Grün/Türkis).
Nur Anlehnung an draw.io – kein offizielles Logo (Markenrecht).
Benötigt: pip install pillow
"""

from PIL import Image, ImageDraw
import os

BRAND_BLUE = "#0066B3"

def create_color_icon():
    """Erstellt das 192x192 Farb-Icon: Flowchart-Motiv."""
    size = 192
    img = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    
    draw.rectangle([0, 0, size, size], fill=BRAND_BLUE)
    
    # Flowchart-Symbol in der Safe Area (ca. 120x120 mittig): 3 Rechtecke + Linien
    rect_size = 28
    margin = 52  # (192 - 88) / 2 ≈ 52, Inhalt ~88px < 120
    cx = size // 2
    
    # Oberes Rechteck (Start)
    draw.rectangle(
        [cx - rect_size // 2, margin, cx + rect_size // 2, margin + rect_size],
        fill="white", outline="white", width=2
    )
    # Unteres linkes Rechteck
    draw.rectangle(
        [margin, size - margin - rect_size, margin + rect_size, size - margin],
        fill="white", outline="white", width=2
    )
    # Unteres rechtes Rechteck
    draw.rectangle(
        [size - margin - rect_size, size - margin - rect_size,
         size - margin, size - margin],
        fill="white", outline="white", width=2
    )
    # Verbindungslinien (Pfeil-ähnlich)
    draw.line(
        [cx, margin + rect_size, margin + rect_size // 2, size - margin - rect_size],
        fill="white", width=3
    )
    draw.line(
        [cx, margin + rect_size, size - margin - rect_size // 2, size - margin - rect_size],
        fill="white", width=3
    )
    return img

def create_outline_icon():
    """Erstellt das 32x32 Outline-Icon für die Teams-App-Leiste (Hell/Dunkel)."""
    size = 32
    img = Image.new('RGBA', (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    stroke = "#242424"  # funktioniert auf hellem und dunklem Hintergrund
    
    # Gleiches Motiv wie Color, nur als Outline: Rechtecke als Rahmen + Linien
    rect_size = 8
    margin = 6
    cx = size // 2
    
    # Oberes Rechteck (Outline)
    draw.rectangle(
        [cx - rect_size // 2, margin, cx + rect_size // 2, margin + rect_size],
        outline=stroke, width=1
    )
    draw.rectangle(
        [margin, size - margin - rect_size, margin + rect_size, size - margin],
        outline=stroke, width=1
    )
    draw.rectangle(
        [size - margin - rect_size, size - margin - rect_size,
         size - margin, size - margin],
        outline=stroke, width=1
    )
    draw.line(
        [cx, margin + rect_size, margin + rect_size // 2, size - margin - rect_size],
        fill=stroke, width=1
    )
    draw.line(
        [cx, margin + rect_size, size - margin - rect_size // 2, size - margin - rect_size],
        fill=stroke, width=1
    )
    return img

def main():
    """Hauptfunktion"""
    # Pfad zum manifest-Ordner
    script_dir = os.path.dirname(os.path.abspath(__file__))
    manifest_dir = os.path.join(os.path.dirname(script_dir), 'public', 'manifest')
    
    # Sicherstellen, dass der Ordner existiert
    os.makedirs(manifest_dir, exist_ok=True)
    
    # Icons erstellen
    print("Erstelle color.png (192x192)...")
    color_icon = create_color_icon()
    color_path = os.path.join(manifest_dir, 'color.png')
    color_icon.save(color_path, 'PNG')
    print(f"✓ Gespeichert: {color_path}")
    
    print("\nErstelle outline.png (32x32)...")
    outline_icon = create_outline_icon()
    outline_path = os.path.join(manifest_dir, 'outline.png')
    outline_icon.save(outline_path, 'PNG')
    print(f"✓ Gespeichert: {outline_path}")
    
    print("\n✅ Icons erfolgreich erstellt!")
    print("\nNächste Schritte:")
    print("1. Überprüfe die Icons in public/manifest/")
    print("2. Passe sie nach Bedarf mit einem Bildbearbeitungsprogramm an")
    print("3. Erstelle das App-Package mit: cd public/manifest && zip teams-app.zip manifest.json color.png outline.png")

if __name__ == '__main__':
    try:
        from PIL import Image, ImageDraw
        main()
    except ImportError:
        print("❌ Fehler: Pillow ist nicht installiert.")
        print("\nBitte installiere es mit:")
        print("  pip install pillow")
        print("\noder:")
        print("  pip3 install pillow")
        exit(1)
