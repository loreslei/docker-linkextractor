#!/bin/bash

echo "==================================================="
echo "  AUTOMATIZADOR DE TESTES - LINK EXTRACTOR"
echo "==================================================="
echo ""
echo "IMPORTANTE: Certifique-se de que o container da versao escolhida"
echo "esta rodando (via docker-compose up -d) na pasta correspondente."
echo ""
echo "Escolha qual versao do servico testar:"
echo "[1] Python - Sem Cache (step3, porta 5000)"
echo "[2] Python - Com Cache (step5, porta 5000)"
echo "[3] Ruby   - Sem Cache (step6-no-cache, porta 4568)"
echo "[4] Ruby   - Com Cache (step6, porta 4567)"
read -p "Digite o numero correspondente: " ESCOLHA

case "$ESCOLHA" in
    1) 
        VERSAO="python_sem_cache"
        PORT=5000
        ;;
    2) 
        VERSAO="python_com_cache"
        PORT=5000
        ;;
    3) 
        VERSAO="ruby_sem_cache"
        PORT=4568
        ;;
    4) 
        VERSAO="ruby_com_cache"
        PORT=4567
        ;;
    *) 
        echo "Opcao invalida! Fechando..."
        exit 1 
        ;;
esac

echo ""
echo "==================================================="
echo "  VERIFICANDO SERVIÇO: $VERSAO (porta $PORT)"
echo "==================================================="

# Verifica se o serviço está respondendo
echo "Testando conexão com http://localhost:$PORT/api/http://example.com..."
if ! curl -s --max-time 5 http://localhost:$PORT/api/http://example.com > /dev/null 2>&1; then
    echo "✗ ERRO: Serviço não está respondendo na porta $PORT!"
    echo "Certifique-se de que o container está rodando."
    exit 1
fi

echo "✓ Serviço disponível!"

# Cria a pasta de resultados para esta versão específica
mkdir -p "resultados/$VERSAO"

echo ""
echo "==================================================="
echo "  INICIANDO TESTES PARA: $VERSAO"
echo "==================================================="

# Loop das 3 cargas solicitadas
for L in leve medio pesado; do
    
    # Define a intensidade de cada teste (Ajuste os valores se precisar)
    case "$L" in
        leve)   USERS=20; RATE=1 ;;
        medio)  USERS=50; RATE=3 ;;
        pesado) USERS=100; RATE=5 ;;
    esac

    echo ""
    echo "--- Carga $L ($USERS users, rate $RATE) ---"
    
    # Executa o Locust
    locust -f locust-scripts/locustfile.py --host http://localhost:$PORT --headless -u $USERS -r $RATE --run-time 3m --csv="resultados/$VERSAO/resultado_$L"
    
done

echo ""
echo "==================================================="
echo "TESTES FINALIZADOS COM SUCESSO PARA $VERSAO"
echo "Os CSVs estao na pasta: resultados/$VERSAO"
echo "==================================================="

read -p "Pressione Enter para finalizar..."