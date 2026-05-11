@echo off
setlocal EnableDelayedExpansion
chcp 65001 >nul

echo ===================================================
echo   AUTOMATIZADOR DE TESTES - LINK EXTRACTOR
echo ===================================================
echo Certifique-se de que o container da versao escolhida
echo ja esta rodando (via docker-compose up -d) na porta 5000.
echo.

echo Escolha qual versao do servico esta rodando agora:
echo [1] Python - Sem Cache
echo [2] Python - Com Cache
echo [3] Ruby   - Sem Cache
echo [4] Ruby   - Com Cache
set /p ESCOLHA="Digite o numero correspondente: "

if "%ESCOLHA%"=="1" set VERSAO=python_sem_cache
if "%ESCOLHA%"=="2" set VERSAO=python_com_cache
if "%ESCOLHA%"=="3" set VERSAO=ruby_sem_cache
if "%ESCOLHA%"=="4" set VERSAO=ruby_com_cache

if "%VERSAO%"=="" (
    echo Opcao invalida! Fechando...
    pause
    exit /b
)

echo.
echo ===================================================
echo   INICIANDO TESTES PARA: !VERSAO!
echo ===================================================

:: Cria a pasta de resultados para esta versão específica
if not exist "resultados\!VERSAO!" mkdir "resultados\!VERSAO!"

:: Loop das 3 cargas solicitadas
FOR %%L IN (leve medio pesado) DO (
    
    :: Define a intensidade de cada teste (Ajuste os valores se precisar)
    if "%%L"=="leve" ( set USERS=160 & set RATE=4 )
    if "%%L"=="medio" ( set USERS=240 & set RATE=10 )
    if "%%L"=="pesado" ( set USERS=360 & set RATE=13 )

    echo.
    echo --- Carga %%L ^(!USERS! users^) ---
    
    :: Executa o Locust localmente apontando para o localhost (geralmente porta 5000)
    :: Se o seu Locust roda via Docker, substitua a linha abaixo pelo comando do docker-compose run
    locust -f locustfile.py --host http://localhost:5000 --headless -u !USERS! -r !RATE! --run-time 3m --csv=resultados\!VERSAO!\resultado_%%L
)

echo.
echo ===================================================
echo TESTES FINALIZADOS COM SUCESSO PARA !VERSAO!
echo Os CSVs estao na pasta: resultados/!VERSAO!
echo ===================================================
pause