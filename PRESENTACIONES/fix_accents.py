# Reparar encoding y restaurar acentos
import os

file_path = 'presentacion.html'

# Leer el archivo con diferentes encodings
content = None
for encoding in ['utf-8', 'iso-8859-1', 'cp1252', 'latin-1']:
    try:
        with open(file_path, 'r', encoding=encoding) as f:
            content = f.read()
        print(f"Detectado encoding: {encoding}")
        break
    except Exception as e:
        print(f"Falló {encoding}: {e}")

if content is None:
    print("No se pudo leer el archivo")
    exit(1)

# Reemplazos para caracteres corruptos (UTF-8 mal interpretado como Latin-1)
replacements = {
    'Descripciรณn': 'Descripción',
    'descripciรณn': 'descripción',
    'Cรณmo': 'Cómo',
    'cรณmo': 'cómo',
    'contraseรฑa': 'contraseña',
    'Contraseรฑa': 'Contraseña',
    'mรญnimo': 'mínimo',
    'Mรญnimo': 'Mínimo',
    'mรกximo': 'máximo',
    'Mรกximo': 'Máximo',
    'mayรบscula': 'mayúscula',
    'minรบscula': 'minúscula',
    'nรบmero': 'número',
    'Nรบmero': 'Número',
    'รบnico': 'único',
    'รฐnico': 'único',
    'Uรผnico': 'Único',
    'unicode': 'Unicode',
    'รชnico': 'único',
    'รฎnico': 'único',
    'รณper': 'oper',
    'elaboraci': 'elaboración',
    'auditori': 'auditoría',
    'Auditori': 'Auditoría',
    'proteccin': 'protección',
    'eliminacin': 'eliminación',
    'Evaluacin': 'Evaluación',
    'evaluacin': 'evaluación',
    'automtic': 'automático',
    'Automtic': 'Automático',
    'Anlisis': 'Análisis',
    'anlisis': 'análisis',
    'Propsito': 'Propósito',
    'propsito': 'propósito',
}

for old, new in replacements.items():
    if old in content:
        content = content.replace(old, new)
        print(f"Reemplazado: {old} -> {new}")

# Guardar con UTF-8
with open(file_path, 'w', encoding='utf-8') as f:
    f.write(content)

print('Archivo reparado y guardado como UTF-8')
