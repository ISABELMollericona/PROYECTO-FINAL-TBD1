# Diagnosticar encoding del archivo
with open('presentacion.html', 'rb') as f:
    data = f.read(20000)  # Leer más bytes para una mejor detección
    
try:
    text = data.decode('utf-8')
    print('ESTADO: Archivo está en UTF-8')
    if 'Descripción' in text:
        print('ACENTOS: Presentes y correctos (UTF-8)')
    else:
        print('ACENTOS: NO encontrados')
        # Buscar caracteres dañados
        if 'Descripci' in text:
            idx = text.find('Descripci')
            print(f'Fragmento: ...{text[idx:idx+30]}...')
except UnicodeDecodeError as e:
    print(f'ENCODING: NO es UTF-8 - {e}')
    # Intenta otro encoding
    text = data.decode('iso-8859-1', errors='replace')
    if 'Descripción' in text:
        print('ACENTOS: Correctos en ISO-8859-1')
    elif 'Descripciรณn' in text:
        print('ACENTOS: Corruptos (UTF-8 con acentos mal interpretado)')
    print('ACCIÓN RECOMENDADA: Convertir de ISO-8859-1 a UTF-8')
