#!/usr/bin/env python3
# -*- coding: utf-8 -*-

# Lee el archivo como bytes puros
with open('presentacion.html', 'rb') as f:
    data = f.read()

# Decodifica como ISO-8859-1 (que es lo que ve el sistema)
text = data.decode('iso-8859-1', errors='replace')

# Diccionario de reemplazos
replacements = {
    'Descripción': 'Descripción',  # Verificar
    'Descripci': 'Descripción',
    'descripci': 'descripción',
    'Contrasea': 'Contraseña',
    'contraseña': 'contraseña',
    'Cmo': 'Cómo',
    'cmo': 'cómo',
    'mínimo': 'mínimo',
    'máximo': 'máximo',
    'número': 'número',
    'único': 'único',
    'Autenticacin': 'Autenticación',
    'Gestin': 'Gestión',
    'Validacin': 'Validación',
    'Proteccin': 'Protección',
    'Auditori': 'Auditoría',
    'Evaluacin': 'Evaluación',
    'Eliminacin': 'Eliminación',
}

# Aplicar reemplazos
print("Iniciando reemplazos...")
for old, new in replacements.items():
    if old in text:
        print(f"Encontrado '{old}', reemplazando...")
        text = text.replace(old, new)

# Guardar como UTF-8
print("Guardando como UTF-8...")
with open('presentacion.html', 'w', encoding='utf-8') as f:
    f.write(text)

print("¡Hecho!")
