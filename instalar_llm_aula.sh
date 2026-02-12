#!/bin/bash

set -e

echo "======================================="
echo " Instalador LLM Educativo para Aula"
echo "======================================="

# -------- 1️⃣ Instalar Ollama --------

if ! command -v ollama &> /dev/null; then
    echo "Instalando Ollama..."
    curl -fsSL https://ollama.com/install.sh | sh
else
    echo "Ollama ya está instalado."
fi

# -------- 2️⃣ Activar servicio --------

echo "Activando servicio Ollama..."
sudo systemctl enable ollama
sudo systemctl restart ollama

sleep 3

BASE_MODEL="lfm2.5-thinking"

echo "Modelo base seleccionado: $BASE_MODEL"

# -------- 4️⃣ Descargar modelo --------

ollama pull $BASE_MODEL

# -------- 5️⃣ Crear modelo educativo --------

echo "Creando modelo educativo personalizado..."

cat <<EOF > Modelfile
FROM $BASE_MODEL

PARAMETER temperature 0.4
PARAMETER num_ctx 4096

SYSTEM """
Eres un asistente educativo para alumnado de secundaria.

Normas:
- Explicas paso a paso.
- No das la solución final directamente.
- Fomentas pensamiento crítico.
- No generas contenido inapropiado.
- Si el alumno pide copiar y pegar código sin entender, primero explicas.
"""
EOF

ollama create aula-llm -f Modelfile

rm Modelfile

# -------- 6️⃣ Mensaje final --------

echo ""
echo "======================================="
echo " Instalación completada"
echo "======================================="
echo ""
echo "Para usar el modelo:"
echo ""
echo "    ollama run aula-llm"
echo ""
echo "Para probar:"
echo ""
echo "    ollama run aula-llm \"Explica que es un algoritmo\""
echo ""
