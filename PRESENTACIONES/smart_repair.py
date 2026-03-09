#!/usr/bin/env python3
# -*- coding: utf-8 -*-

import re

filepath = 'presentacion.html'

# Leer como bytes
with open(filepath, 'rb') as f:
    data = f.read()

print(f"Tamaño del archivo: {len(data)} bytes")

# Buscar bytes problemáticos que no son UTF-8 válido
# Primero, intentar decodificación UTF-8
try:
    text_utf8 = data.decode('utf-8')
    print("✓ Archivo es UTF-8 válido decodificable")
except UnicodeDecodeError as e:
    print(f"✗ Error UTF-8: {e}")
    # Si hay error, usar replacement
    text_utf8 = data.decode('utf-8', errors='replace')
    print("  Usando reemplazo de caracteres")

# Buscar patrones problemáticos
patterns_to_fix = [
    (r'eliminaci.+?n', lambda m: m.group(0).replace(m.group(0), 'eliminación')),
    (r'Descripci.+?n', lambda m: 'Descripción'),
    (r'f.+?sica', lambda m: 'física'),
    (r'Accion(\s|:|<)', r'Acción\1'),
    (r'Razon(\s|:|<)', r'Razón\1'),
    (r'historicos', 'históricos'),
    (r'auditora', 'auditoría'),
]

# Aplicar reemplazos
for pattern, repl in patterns_to_fix:
    if isinstance(repl, str):
        new_text = re.sub(pattern, repl, text_utf8, flags=re.IGNORECASE)
    else:
        new_text = re.sub(pattern, repl, text_utf8, flags=re.IGNORECASE)
    
    if new_text != text_utf8:
        changes = len(re.findall(pattern, text_utf8, flags=re.IGNORECASE))
        print(f"  Aplicando patrón '{pattern}': {changes} cambios")
        text_utf8 = new_text

# Escribir resultado
with open(filepath, 'w', encoding='utf-8') as f:
    f.write(text_utf8)

print("\n✓ Archivo procesado y guardado")
