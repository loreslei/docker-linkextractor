#!/bin/bash

echo "==================================================="
echo "  ANALISADOR DE RESULTADOS - LINK EXTRACTOR"
echo "==================================================="
echo ""

if [ $# -eq 0 ]; then
    echo "Uso: $0 <versao>"
    echo "Versões disponíveis:"
    ls resultados/ 2>/dev/null || echo "Nenhuma versão encontrada em resultados/"
    exit 1
fi

VERSAO=$1
DIR="resultados/$VERSAO"

if [ ! -d "$DIR" ]; then
    echo "Diretório $DIR não encontrado!"
    exit 1
fi

echo "Analisando resultados para: $VERSAO"
echo ""

for L in leve medio pesado; do
    CSV="$DIR/resultado_${L}_stats.csv"

    if [ ! -f "$CSV" ]; then
        echo "CSV não encontrado: $CSV"
        continue
    fi

    echo "--- $L ---"

    # Extrair métricas do CSV (assumindo que a linha 2 contém os dados)
    LINE=$(sed -n '2p' "$CSV")

    # Parse CSV (formato: Name,Request Count,Failure Count,Median Response Time,Average Response Time,Min Response Time,Max Response Time,Avg Content Length,Requests/s)
    IFS=',' read -r NAME REQ_COUNT FAIL_COUNT MEDIAN AVG MIN MAX CONTENT_LENGTH RPS <<< "$LINE"

    # Calcular % de falhas
    if [ "$REQ_COUNT" -gt 0 ]; then
        FAIL_PCT=$((FAIL_COUNT * 100 / REQ_COUNT))
    else
        FAIL_PCT=0
    fi

    echo "  Requests: $REQ_COUNT"
    echo "  Falhas: $FAIL_COUNT ($FAIL_PCT%)"
    echo "  Tempo Médio: ${AVG}ms"
    echo "  Tempo Mediano: ${MEDIAN}ms"
    echo "  RPS: $RPS"
    echo ""

done

echo "==================================================="
echo "CRITÉRIOS ESPERADOS:"
echo "- Leve: Baixo tempo, sem estresse"
echo "- Médio: 0% falhas, tempo ~2x do leve"
echo "- Pesado: <10% falhas, tempo ~2x do médio"
echo "==================================================="