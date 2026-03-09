#!/usr/bin/env python3
# -*- coding: utf-8 -*-

filepath = 'presentacion.html'

# Leer como bytes
with open(filepath, 'rb') as f:
    content_bytes = f.read()

# Buscar bytes específicos problemáticos
# UTF-8 para ó es: 0xC3 0xB3
# UTF-8 para á es: 0xC3 0xA1
# UTF-8 para é es: 0xC3 0xA9
# UTF-8 para í es: 0xC3 0xAD
# UTF-8 para ú es: 0xC3 0xBA

# Si estos bytes "UTF-8 válidos" están siendo mostrados como caracteres corruptos,
# es porque Windows/el navegador no está interpretando el archivo como UTF-8

# Buscar secuencias problemáticas
problematic_sequences = [
    (b'\xc3\xb3', 'ó'),  # ó en UTF-8
    (b'\xc3\xa1', 'á'),  # á en UTF-8
    (b'\xc3\xa9', 'é'),  # é en UTF-8
    (b'\xc3\xad', 'í'),  # í en UTF-8
    (b'\xc3\xba', 'ú'),  # ú en UTF-8
]

print("Buscando secuencias de bytes UTF-8 en el archivo:")
for byte_seq, char in problematic_sequences:
    count = content_bytes.count(byte_seq)
    if count > 0:
        print(f"  {byte_seq.hex()}: {count} instancias de '{char}'")

# Ahora decodificar como UTF-8 (ya que eso es lo que son los bytes)
text = content_bytes.decode('utf-8', errors='replace')

# Contar caracteres de reemplazo (U+FFFD)
replacement_count = text.count('\ufffd')
print(f"\nCaracteres U+FFFD (reemplazo de encoding): {replacement_count}")

# Buscar patrones problemáticos comunes
patterns = ['eliminaci', 'Descripci', 'fisica', 'f◊sica']
for pattern in patterns:
    if pattern in text:
        idx = text.index(pattern)
        print(f"Encontrado '{pattern}' en posición {idx}: ...{text[max(0, idx-10):idx+30]}...")
