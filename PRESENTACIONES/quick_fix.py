#!/usr/bin/env python3
# -*- coding: utf-8 -*-

import os

filepath = 'presentacion.html'

# Leer como bytes puros
with open(filepath, 'rb') as f:
    content_bytes = f.read()

# Los bytes en el archivo SON UTF-8 válido
# Solo necesitamos decodificarlos correctamente como UTF-8
try:
    text = content_bytes.decode('utf-8')
    print("✓ Archivo es UTF-8 válido")
except UnicodeDecodeError as e:
    print(f"Error decodificando como UTF-8: {e}")
    # Si hay error, probablemente tiene mezcla de encodings
    # Reemplazar caracteres corruptos comunes
    text = content_bytes.decode('utf-8', errors='replace')

# Reemplazos específicos para caracteres corruptos vistos en la captura
replacements = {
    'eliminaci◊n': 'eliminación',
    'eliminaci\ufffd': 'eliminación',
    'Descripci◊n': 'Descripción',
    'f◊sica': 'física',
    '◊': 'ó',
    '◈': 'á',
    '◆': 'é',
    '◇': 'í',
    '◉': 'ú',
}

for corrupted, fixed in replacements.items():
    if corrupted in text:
        text = text.replace(corrupted, fixed)
        print(f"  Reemplazado: '{corrupted}' → '{fixed}'")

# Escribir con UTF-8
with open(filepath, 'w', encoding='utf-8', newline='') as f:
    f.write(text)

print(f"✓ Archivo {filepath} procesado y guardado como UTF-8")
