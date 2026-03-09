#!/usr/bin/env python3
# -*- coding: utf-8 -*-

import os

# Ruta del archivo
filepath = 'presentacion.html'

# Leer el archivo como bytes puros
with open(filepath, 'rb') as f:
    content_bytes = f.read()

# Intentar decodificar como UTF-8 (ignorar errores para ver qué pasa)
try:
    # Primero intentamos interpretarlo como si fuera ISO-8859-1 interpretado mal
    # Los bytes UTF-8 de acentos (2 bytes) fueron leídos como caracteres ISO-8859-1
    text = content_bytes.decode('utf-8', errors='replace')
    
    # Ahora busca caracteres reemplazados (◊, etc)
    if '◊' in text or '◈' in text or '\ufffd' in text:
        print("Detectado: Encoding corrupto con caracteres de reemplazo")
        # El archivo tiene UTF-8 pero con errores de interpretación
        # Necesitamos decodificar como latin-1 (ISO-8859-1) ya que eso fue lo que pasó
        text = content_bytes.decode('iso-8859-1')
        
        # Ahora aplicamos conversión hacia atrás
        # Los caracteres dobles de ISO-8859-1 son actualmente UTF-8 bytes mal interpretados
        text_fixed = text.encode('iso-8859-1').decode('utf-8', errors='replace')
        
except Exception as e:
    print(f"Error en UTF-8: {e}")
    # Intentar con ISO-8859-1 directo
    text = content_bytes.decode('iso-8859-1', errors='replace')
    text_fixed = text

# Escribir el archivo corregido en UTF-8
with open(filepath, 'w', encoding='utf-8', newline='') as f:
    f.write(text_fixed)

print(f"✓ Archivo {filepath} convertido a UTF-8 correctamente")
