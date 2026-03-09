#!/usr/bin/env python3
# -*- coding: utf-8 -*-

filepath = 'presentacion.html'

# Leer archivo como texto UTF-8
with open(filepath, 'r', encoding='utf-8', errors='replace') as f:
    content = f.read()

# Buscar y reemplazar los caracteres de reemplazo problemáticos
# El símbolo \ufffd es el "replacement character" que Python usa cuando no puede decodificar

# Reemplazos específicos basados en el contexto
replacements = [
    # eliminación con símbolo corrompido
    ('eliminaci\uffdn', 'eliminación'),
    ('eliminaci\u00ffn', 'eliminación'),
    # Descripción con símbolo corrompido
    ('Descripci\uffdn', 'Descripción'),
    ('Descripci\u00ffn', 'Descripción'),
    # física
    ('f\ufffdsica', 'física'),
    ('f\u00fdsica', 'física'),
    # Acción (sin acento)
    ('Accion', 'Acción'),
    ('accion', 'acción'),
    # Razón
    ('Razon', 'Razón'),
    ('razon', 'razón'),
    # históricos
    ('historicos', 'históricos'),
    # auditoría
    ('auditora', 'auditoría'),
    ('Auditora', 'Auditoría'),
    # Ação -> Acción
    ('Acao', 'Acción'),
    ('acao', 'acción'),
]

print(f"Procesando {filepath}...")
changes = 0

for old, new in replacements:
    if old in content:
        count = content.count(old)
        content = content.replace(old, new)
        print(f"  Reemplazado {count}x: '{old}' → '{new}'")
        changes += count

# Escribir archivo corregido
with open(filepath, 'w', encoding='utf-8') as f:
    f.write(content)

print(f"\n✓ Completado: {changes} reemplazos realizados")
