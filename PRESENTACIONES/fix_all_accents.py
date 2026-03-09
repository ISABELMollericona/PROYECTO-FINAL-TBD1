#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
Reparador de acentos - Convierte archivo con encoding corrupto a UTF-8 limpio
"""

import sys

fichero = 'presentacion.html'

# Leer el archivo como ISO-8859-1 (que es lo que parece ser)
with open(fichero, 'r', encoding='iso-8859-1', errors='replace') as f:
    contenido = f.read()

# Diccionario de reemplazos - de caracteres corruptos a correctos
reemplazos = {
    # Caracteres comunes corruptos (UTF-8 mal interpretado como ISO-8859-1)
    '': 'á',
    '': 'é',
    '': 'í',
    '': 'ó',
    '': 'ú',
    '': 'À', 
    '': 'È',
    '': 'Ì',
    '': 'Ò',
    '': 'Ù',
    '': 'ñ',
    '': 'Ñ',
    
    # Palabras específicas
    'Autenticacin': 'Autenticación',
    'autenticacin': 'autenticación',
    'Autenticacion': 'Autenticación',
    'Implementacin': 'Implementación',
    'implementacin': 'implementación',
    'Gestin': 'Gestión',
    'gestin': 'gestión',
    'Validacin': 'Validación',
    'validacin': 'validación',
    'Validacion': 'Validación',
    'Descripcin': 'Descripción',
    'descripcin': 'descripción',
    'Descripcin': 'Descripción',
    'Contrasea': 'Contraseña',
    'contrasea': 'contraseña',
    'Contrasea': 'Contraseña',
    'Proteccin': 'Protección',
    'proteccin': 'protección',
    'Ttulo': 'Título',
    'ttulo': 'título',
    'Titulo': 'Título',
    'Mnimo': 'Mínimo',
    'mnimo': 'mínimo',
    'Minimo': 'Mínimo',
    'Mximo': 'Máximo',
    'mximo': 'máximo',
    'Maximo': 'Máximo',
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
    'nico': 'único',
    'Auditoría': 'Auditoría',  # Por si acaso
    'Auditora': 'Auditoría',
    'auditora': 'auditoría',
    'Auditori': 'Auditoría',
    'auditori': 'auditoría',
    'Eliminacin': 'Eliminación',
    'eliminacin': 'eliminación',
    'Evaluacin': 'Evaluación',
    'evaluacin': 'evaluación',
    'Operacin': 'Operación',
    'operacin': 'operación',
    'Puntuacin': 'Puntuación',
    'puntuacin': 'puntuación',
    'Restriccin': 'Restricción',
    'restriccin': 'restricción',
    'Funcin': 'Función',
    'funcin': 'función',
    'Informacin': 'Información',
    'informacin': 'información',
    'Duracion': 'Duración',
    'duracion': 'duración',
    'Duraci': 'Duración',
    'duraci': 'duración',
    'Generacion': 'Generación',
    'generacion': 'generación',
    'Generaci': 'Generación',
    'generaci': 'generación',
    'Expiracin': 'Expiración',
    'expiracion': 'expiración',
    'Expiracin': 'Expiración',
    'expiraci': 'expiración',
    'Encriptaci': 'Encriptación',
    'encriptaci': 'encriptación',
    'Activaci': 'Activación',
    'activaci': 'activación',
    'Implementaci': 'Implementación',
    'implementaci': 'implementación',
    'Cifrado': 'Cifrado',  # Este debería estar bien
    'Teléfono': 'Teléfono',  # Por si acaso
    'Telfono': 'Teléfono',
    'telfono': 'teléfono',
    'Cdula': 'Cédula',
    'cedula': 'cédula',
    'Cédula': 'Cédula',
    'Identificacin': 'Identificación',
    'identificacin': 'identificación',
    'Garantía': 'Garantía',
    'Garant': 'Garantía',
    'garant': 'garantía',
    'Aplicaci': 'Aplicación',
    'aplicaci': 'aplicación',
    'Protecci': 'Protección',
    'protecci': 'protección',
    'Parmetro': 'Parámetro',
    'parmetro': 'parámetro',
    'Parametro': 'Parámetro',
    'parametro': 'parámetro',
    'Sesión': 'Sesión',
    'Sesin': 'Sesión',
    'sesin': 'sesión',
    'Sesion': 'Sesión',
    'sesion': 'sesión',
    'Petici': 'Petición',
    'peticin': 'petición',
    'Limite': 'Límite',
    'limite': 'límite',
    'Lmite': 'Límite',
    'lmite': 'límite',
    'Anomalo': 'Anómalo',
    'anomalo': 'anómalo',
    'Cmo': 'Cómo',
    'cmo': 'cómo',
    'Como': 'Cómo',
    'como': 'cómo',
}

# Aplicar reemplazos
for viejo, nuevo in reemplazos.items():
    if viejo in contenido:
        contenido = contenido.replace(viejo, nuevo)
        print(f"✓ Reemplazado: '{viejo}' → '{nuevo}'")

# Guardar como UTF-8
with open(fichero, 'w', encoding='utf-8') as f:
    f.write(contenido)

print(f"\n✅ Archivo '{fichero}' reparado y convertido a UTF-8")
print(f"   Total de caracteres: {len(contenido)}")
