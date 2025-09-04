#!/bin/bash
# Este comando asegura que si algo falla, el script se detenga inmediatamente.
set -e

echo "--- Iniciando prueba de contenido ---"

# grep -q busca ("quietly") la palabra "Hola" en el archivo.
# Si no la encuentra, grep devolverá un código de error, y set -e detendrá el script.
grep -q "Hola" index.html

echo "✅ Prueba exitosa: La palabra 'Hola' fue encontrada."
