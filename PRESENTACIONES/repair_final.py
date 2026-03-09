#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Reparador definitivo de acentos - Detecta y reemplaza caracteres corruptos
"""

fichero = 'presentacion.html'

# Leer el archivo como bytes para verqué hay realmente
with open(fichero, 'rb') as f:
    contenido_bytes = f.read()

# Intentar decodificar y ver qué encoding tiene
print("Intentando detectar encoding...")
for encoding in ['utf-8', 'iso-8859-1', 'cp1252', 'latin-1']:
    try:
        contenido = contenido_bytes.decode(encoding)
        print(f"✓ Detectado: {encoding}")
        
        # Buscar caracteres problemáticos
        problematicos = []
        for i, char in enumerate(contenido):
            if ord(char) >= 128:  # Caracteres no-ASCII
                if char not in 'áéíóúàèìòùäëïöüâêîôûãõñç':
                    problematicos.append((char, ord(char)))
        
        if problematicos:
            print(f"  Encontrados {len(set(problematicos))} caracteres no-ASCII problemáticos:")
            for char, code in set(problematicos)[:10]:
                print(f"    - '{char}' (U+{code:04X})")
        
        break
    except UnicodeDecodeError:
        continue

# Ahora leer correctamente como ISO-8859-1 y reemplazar
with open(fichero, 'r', encoding='iso-8859-1') as f:
    contenido = f.read()

# Diccionario de reemplazos - caracteres corruptos a correctos
# Estos son los caracteres UTF-8 mal decodificados como ISO-8859-1
reemplazos = {
    'Â': 'Á',
    'â': 'á',
    'È': 'É', 
    'è': 'é',
    'Ì': 'Í',
    'ì': 'í',
    'Ò': 'Ó',
    'ò': 'ó',
    'Ù': 'Ú',
    'ù': 'ú',
    'ã': 'ñ',  # A veces ñ se convierte a ã
    'Ã': 'Ñ',
    'Â': 'A',
    'Ê': 'E',
    'Î': 'I',
    'Ô': 'O',
    'Û': 'U',
    'â': 'a',
    'ê': 'e',
    'î': 'i',
    'ô': 'o',
    'û': 'u',
    '◊': 'á',  # Carácter especial
    'Â¡': 'á',
    'Â©': 'é',
    'Â­': 'í',
    'Â³': 'ó',
    'Âº': 'ú',
    '¡': 'á',
    '©': 'é',
    '­': 'í',
    '³': 'ó',
    'º': 'ú',
}

# Aplicar reemplazos
cambios = 0
for viejo, nuevo in reemplazos.items():
    if viejo in contenido:
        contenido = contenido.replace(viejo, nuevo)
        cambios += contenido.count(nuevo)
        print(f"✓ Reemplazado: '{viejo}' → '{nuevo}'")

# Ahora hacer reemplazos de palabras comunes
palabras = {
    'Descripcin': 'Descripción',
    'descripcion': 'descripción',
    'Descripcin': 'Descripción',
    'Autenticacin': 'Autenticación',
    'autenticacin': 'autenticación',
    'Validacin': 'Validación',
    'validacin': 'validación',
    'Contrasea': 'Contraseña',
    'contrasea': 'contraseña',
    'Proteccin': 'Protección',
    'proteccin': 'protección',
    'Titlo': 'Título',
    'ttulo': 'título',
    'Minimo': 'Mínimo',
    'minimo': 'mínimo',
    'Maximo': 'Máximo',
    'maximo': 'máximo',
    'Mayuscula': 'Mayúscula',
    'mayuscula': 'mayúscula',
    'Minuscula': 'Minúscula',
    'minuscula': 'minúscula',
    'Numero': 'Número',
    'numero': 'número',
    'Numeros': 'Números',
    'numeros': 'números',
    'Unico': 'Único',
    'unico': 'único',
    'Anico': 'Único',
    'anico': 'único',
    'Cmo': 'Cómo',
    'cmo': 'cómo',
    'Auditora': 'Auditoría',
    'auditora': 'auditoría',
    'Eliminacin': 'Eliminación',
    'eliminacin': 'eliminación',
    'Gestin': 'Gestión',
    'gestin': 'gestión',
    'Evaluacin': 'Evaluación',
    'evaluacin': 'evaluación',
}

for viejo, nuevo in palabras.items():
    if viejo in contenido:
        contenido = contenido.replace(viejo, nuevo)
        print(f"✓ Reemplazado palabra: '{viejo}' → '{nuevo}'")

# Guardar como UTF-8
with open(fichero, 'w', encoding='utf-8') as f:
    f.write(contenido)

print(f"\n✅ Archivo '{fichero}' REPARADO y convertido a UTF-8")
print(f"   Total de caracteres: {len(contenido)}")
