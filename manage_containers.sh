#!/bin/bash

echo "==================================================="
echo "  GERENCIADOR DE CONTAINERS - LINK EXTRACTOR"
echo "==================================================="
echo ""
echo "Escolha a operação:"
echo "[1] Iniciar Python - Sem Cache (step3)"
echo "[2] Iniciar Python - Com Cache (step5)"
echo "[3] Iniciar Ruby - Sem Cache (step6-no-cache)"
echo "[4] Iniciar Ruby - Com Cache (step6)"
echo "[5] Parar todos os containers"
echo "[6] Ver status dos containers"
read -p "Digite o numero correspondente: " OPCAO

case "$OPCAO" in
    1)
        echo "Iniciando Python - Sem Cache..."
        cd linkextractor/step3
        docker-compose up -d
        echo "✓ Container iniciado. API disponível em: http://localhost:5000"
        ;;
    2)
        echo "Iniciando Python - Com Cache..."
        cd linkextractor/step5
        docker-compose up -d
        echo "✓ Container iniciado. API disponível em: http://localhost:5000"
        ;;
    3)
        echo "Iniciando Ruby - Sem Cache..."
        cd linkextractor/step6-no-cache
        docker-compose up -d
        echo "✓ Container iniciado. API disponível em: http://localhost:4568"
        ;;
    4)
        echo "Iniciando Ruby - Com Cache..."
        cd linkextractor/step6
        docker-compose up -d
        echo "✓ Container iniciado. API disponível em: http://localhost:4567"
        ;;
    5)
        echo "Parando todos os containers..."
        cd linkextractor/step3 && docker-compose down 2>/dev/null || true
        cd ../step5 && docker-compose down 2>/dev/null || true
        cd ../step6-no-cache && docker-compose down 2>/dev/null || true
        cd ../step6 && docker-compose down 2>/dev/null || true
        echo "✓ Todos os containers parados."
        ;;
    6)
        echo "Status dos containers:"
        docker ps --filter "name=step"
        ;;
    *)
        echo "Opcao invalida!"
        exit 1
        ;;
esac

echo ""
read -p "Pressione Enter para continuar..."