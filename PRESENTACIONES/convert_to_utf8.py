# Convertir presentacion.html de ISO-8859-1 a UTF-8
import codecs

# Leer como ISO-8859-1 (el encoding problemático)
with open('presentacion.html', 'r', encoding='iso-8859-1') as f:
    content = f.read()

# Escribir como UTF-8
with open('presentacion.html', 'w', encoding='utf-8') as f:
    f.write(content)

# Verificar
with open('presentacion.html', 'r', encoding='utf-8') as f:
    test_content = f.read()
    
# Contar cuántos acentos están presentes
accent_count = sum(1 for char in test_content if char in 'áéíóúàèìòùäëïöüâêîôûãõäöü')
print(f"Total de caracteres acentuados encontrados: {accent_count}")
