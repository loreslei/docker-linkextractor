# Análise de Testes de Carga - Locust

# Equipe

| Nome                                | Matrícula             |
|-------------------------------------|-----------------------|
| Bianca Oriá Leite                   | 2320323               |
| João Felipe Ribeiro de Melo         | 2315045               |
| João Pedro Ribeiro Mendes           | 2315069               |
| Lorenna Aguiar Nunes                | 2315026               |

## Implementação da versão em Ruby (Sem Cache)
Para criar a versão da API Ruby sem a utilização de cache (`step6-no-cache`), as seguintes alterações foram feitas em relação ao `step6`:
1. **Remoção do Redis**: A dependência `redis` foi removida do arquivo `Gemfile`.
2. **Atualização do `linkextractor.rb`**: 
   - A inicialização do cliente Redis (`Redis.new`) e as configurações de log do cache foram apagadas.
   - A lógica de verificação (HIT/MISS) foi removida do endpoint `/api/*`. A requisição agora passa a extrair os links de forma imediata (`JSON.pretty_generate(extract_links(url))`) a cada chamada, sem guardar ou buscar resultados.
3. **Atualização do Docker Compose**: O serviço `redis` foi retirado do arquivo `docker-compose.yml`, além da remoção das variáveis de ambiente relacionadas.

## Quantidade de Links Encontrados (Tamanho do JSON)
O script realizou consultas nas seguintes URLs, obtendo o seguinte tamanho aproximado de respostas JSON (quantidade de links em `<a>` encontrados na página):
- **tailwindcss.com**: 142 links
- **github.com**: 152 links
- **docker.com**: 130 links
- **coolors.co**: 244 links
- **ubuntu.com**: 252 links
- **nodejs.org**: 47 links
- **reactjs.org**: 98 links
- *amazon.com.br*: 0 links *(O site bloqueia automações e retornou 0 links válidos no payload inicial)*
- *python.org*: 0 links *(Respostas barradas/limitadas no decorrer das requisições seguidas)*
- *ruby-lang.org*: 1 link

## Variação de Usuários e Carga (Locust)
Os testes de carga foram divididos em 3 cenários distintos, com cada um rodando com um limite estrito de 3 minutos de execução:
- **Carga Leve**: 20 usuários simulados simultâneos (Spawn Rate de 1 usuário por segundo).
- **Carga Média**: 50 usuários simulados simultâneos (Spawn Rate de 3 usuários por segundo).
- **Carga Pesada**: 100 usuários simulados simultâneos (Spawn Rate de 5 usuários por segundo).

## Análise e Conclusão dos Gráficos

### 1. Gráfico de Percentil 95 (P95)

<br>
<img width="1200" height="700" alt="Image" src="https://github.com/user-attachments/assets/e2112d19-f5a7-4143-9deb-537d8a62dcbc" />
<br>

O gráfico de tempo de resposta expõe as latências máximas para 95% das requisições (eixo Y em escala logarítmica).
- **Python (com cache)** foi a opção imbatível. Sua resposta para 95% das consultas ficou **abaixo de 10ms**, mesmo na carga pesada.
- **Python (sem cache)** revelou a sobrecarga natural de refazer as consultas de HTML todas as vezes, disparando de ~1300ms (Carga Leve) até picos de 6200ms na Carga Pesada.
- **Ruby (com cache)** entregou uma performance bem instável perto do Python (na faixa de 180ms a 410ms), indicando provável peso maior na requisição de rede e comunicação.
- **Ruby (sem cache)** sofreu com o tempo de interpretação (de 950ms até 2400ms). Curiosamente, apresentou menos escalonamento no tempo de resposta do que o Python sem cache.
**Conclusão**: O uso de Cache (Redis) na API Python proporciona uma performance brutal e com estabilidade inigualável, suportando o volume mais pesado de tráfego sem que a latência sequer sofra impacto perceptível.

### 2. Gráfico de Taxa de Falhas (%)

<br>
<img width="1200" height="700" alt="Image" src="https://github.com/user-attachments/assets/b6b181ff-3e77-44fb-9bb9-49247845062c" />
<br>

Este gráfico ilustra a quantidade de respostas com erro retornadas pelo sistema.
- **Python (com cache)** obteve perfeição em cenário Leve e Médio (0% de falhas) e registrou uma mínima de ~4.96% apenas no cenário mais extremo.
- **Python (sem cache)** não registrou erros do sistema (0%), preferindo aumentar significativamente a latência (tempo de resposta) e o enfileiramento das requisições ao invés de derrubar o serviço com erros 500 ou quebras de parsing.
- **Ruby (com e sem cache)** sofreu consideravelmente com estabilidade. Com cache o erro ficou fixo ao redor de 10%. Na versão "sem cache", a taxa de falha estourou de 18% para 23.7%, apontando instabilidade do uso da biblioteca `Nokogiri` junto com chamadas simultâneas sob estresse de rede.
**Conclusão**: A implementação da stack em Python provou ser muito mais **resiliente** aos gargalos. Mesmo sem a vantagem de velocidade do cache, o serviço entregou com sucesso todas as requisições sem "derrubar" respostas de erro. O ambiente Ruby, neste teste, foi notoriamente sensível à alta simultaneidade.
