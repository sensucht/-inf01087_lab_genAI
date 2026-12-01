# AULA PRÁTICA: USO DE LLMS E ÉTICA

## Parte 1

**Ferramenta Utilizada:** Gemini 4 Hydrogen
**Data da Utilização:** 01/12/26
**Versão:** Gratuita, plano estudantil
**Link para a conversa:** https://share.gemini.google/uoV6jhLAXy11

## Parte 2

**Prompt 1: Explique o que é um Autômato de Büchi**
**Prompt 2: Imagine que sou um completo leigo em computação. Explique, na forma de uma revista científica, o que é um Autômato de Büchi não-determinístico, e como se dá seu uso em diferentes problemas lógicos**

As respostas diferem significativamente entre prompts. Enquanto no primeiro prompt vemos uma explicação extremamente generalista do conceito pedido, ela consegue ainda assim ser mais complexa, de forma que alguém que não tenha tido contato prévio com conceitos de lógica e computação não entenderia. O formato é visivelmente "feito por IA", com presença exaustiva de listas, por exemplo.
O segundo prompt, por sua vez, adiciona mais contexto, pede um conceito mais complexo, mas, devido a formatação da explicação a um formato mais "humano" (uma revista científica), e ao estabelecimento de um público-alvo claro (um leigo), a resposta consegue ser mais simples mesmo falando desse tema mais complexo.

## Parte 3

**Prompt 1: crie um programa (código) que represente a interação entre duas fábricas, sua produção, e duas cidades, que tem lojas a, respectivamente, 320 e 460 km das respectivas fábricas. Cada cidade tem um consumo e demanda aleatórios a cada execução do programa. O preço do combústivel (por km), também deve ser aleatório a cada execução. O programa deve determinar quando cada fábrica deve produzir, e para onde deve mandar seus produtos para obter maior lucro.**

**Código gerado (Python):**

```
import random
import numpy as np
from scipy.optimize import linprog

def simular_logistica():
    # 1. PARÂMETROS FIXOS DAS FÁBRICAS E DISTÂNCIAS
    fabricas = ["Fábrica A", "Fábrica B"]
    cidades = ["Cidade 1", "Cidade 2"]

    # Capacidade máxima de produção de cada fábrica (unidades)
    capacidade_fabrica = [1000, 1200]
    
    # Custo de produção por unidade em cada fábrica (R$)
    custo_producao = [45.00, 40.00]

    # Preço de venda do produto nas lojas de cada cidade (R$)
    preco_venda = [120.00, 135.00]

    # Matriz de distâncias (km): linhas = Fábricas, colunas = Cidades
    # Fábrica A -> Cidade 1 = 320 km | Fábrica B -> Cidade 2 = 460 km
    # Rotas cruzadas possuem distâncias maiores
    distancias = np.array([
        [320, 580],  # Distâncias saindo da Fábrica A (para Cidade 1, Cidade 2)
        [610, 460]   # Distâncias saindo da Fábrica B (para Cidade 1, Cidade 2)
    ])

    # 2. VARIÁVEIS ALEATÓRIAS A CADA EXECUÇÃO
    # Consumo/demanda aleatória de cada cidade (entre 400 e 1300 unidades)
    demanda_cidade = [random.randint(400, 1300) for _ in range(2)]
    
    # Custo do combustível/frete por km transportado por unidade (R$ 0.08 a R$ 0.25)
    custo_combustivel_km = round(random.uniform(0.08, 0.25), 4)

    # 3. CÁLCULO DA MARGEM DE LUCRO POR ROTA (R$ por unidade)
    # Variáveis de decisão: x = [x_A1, x_A2, x_B1, x_B2]
    lucro_unitario = []
    for i in range(2):      # Para cada fábrica
        for j in range(2):  # Para cada cidade
            custo_frete = distancias[i][j] * custo_combustivel_km
            margem = preco_venda[j] - custo_producao[i] - custo_frete
            lucro_unitario.append(margem)

    # Como linprog MINIMIZA, invertemos o sinal do lucro para MAXIMIZAR
    c = [-lucro for lucro in lucro_unitario]

    # 4. RESTRIÇÕES DO PROBLEMA (A_ub * x <= b_ub)
    # Linhas 0 e 1: Capacidade máxima de produção das Fábricas A e B
    # Linhas 2 e 3: Demanda máxima das Cidades 1 e 2 (não envia mais do que consomem)
    A_ub = [
        [1, 1, 0, 0],  # x_A1 + x_A2 <= capacidade_fabrica[0]
        [0, 0, 1, 1],  # x_B1 + x_B2 <= capacidade_fabrica[1]
        [1, 0, 1, 0],  # x_A1 + x_B1 <= demanda_cidade[0]
        [0, 1, 0, 1]   # x_A2 + x_B2 <= demanda_cidade[1]
    ]
    b_ub = [
        capacidade_fabrica[0],
        capacidade_fabrica[1],
        demanda_cidade[0],
        demanda_cidade[1]
    ]

    # Limites das variáveis: produção/envio não pode ser negativo (x >= 0)
    bounds = [(0, None) for _ in range(4)]

    # 5. RESOLUÇÃO VIA PROGRAMAÇÃO LINEAR
    resultado = linprog(c, A_ub=A_ub, b_ub=b_ub, bounds=bounds, method="highs")

    # 6. EXIBIÇÃO DOS RESULTADOS
    print("=" * 60)
    print("SIMULAÇÃO DE PRODUÇÃO E LOGÍSTICA (OTIMIZAÇÃO DE LUCRO)")
    print("=" * 60)
    print(f"Custo de combustível/frete: R$ {custo_combustivel_km:.4f} / km por unidade")
    print(f"Demanda Cidade 1: {demanda_cidade[0]} un. (Preço venda: R$ {preco_venda[0]:.2f})")
    print(f"Demanda Cidade 2: {demanda_cidade[1]} un. (Preço venda: R$ {preco_venda[1]:.2f})")
    print("-" * 60)

    if resultado.success:
        x = np.round(resultado.x, 2)  # Quantidades ótimas [x_A1, x_A2, x_B1, x_B2]
        lucro_maximo = -resultado.fun

        prod_A = x[0] + x[1]
        prod_B = x[2] + x[3]

        print("DECISÃO DE PRODUÇÃO:")
        print(f" -> {fabricas[0]}: Produzir {prod_A:.0f} / {capacidade_fabrica[0]} un. "
              f"(Ociosidade: {capacidade_fabrica[0] - prod_A:.0f} un.)")
        print(f" -> {fabricas[1]}: Produzir {prod_B:.0f} / {capacidade_fabrica[1]} un. "
              f"(Ociosidade: {capacidade_fabrica[1] - prod_B:.0f} un.)")
        print("-" * 60)

        print("PLANO DE DISTRIBUIÇÃO E MARGENS:")
        rotas = [
            (0, 0, x[0], lucro_unitario[0]),
            (0, 1, x[1], lucro_unitario[1]),
            (1, 0, x[2], lucro_unitario[2]),
            (1, 1, x[3], lucro_unitario[3])
        ]
        for fab_idx, cid_idx, qtd, margem in rotas:
            status = "ENVIAR" if qtd > 0 else "NÃO ENVIAR"
            print(f" [{status:^10}] {fabricas[fab_idx]} -> {cidades[cid_idx]} "
                  f"({distancias[fab_idx][cid_idx]} km): {qtd:6.0f} un. | "
                  f"Lucro unit.: R$ {margem:6.2f}")

        print("-" * 60)
        atend_C1 = x[0] + x[2]
        atend_C2 = x[1] + x[3]
        print(f"Atendimento Cidade 1: {atend_C1:.0f} / {demanda_cidade[0]} un.")
        print(f"Atendimento Cidade 2: {atend_C2:.0f} / {demanda_cidade[1]} un.")
        print("=" * 60)
        print(f"LUCRO LÍQUIDO MÁXIMO ESTIMADO: R$ {lucro_maximo:,.2f}")
        print("=" * 60)
    else:
        print("Não foi possível encontrar uma solução ótima.")

if __name__ == "__main__":
    simular_logistica()

```

**Explicação do código:**

Primeiramente, são importados algumas bibliotecas necessárias. Random possibilita gerar numeros "aleatórios", enquanto numpy permite adicionar arrays e matrizes multidimensionais e operações com esses elementos, scipy.optmize é um escopo limitado de scipy (biblioteca para computação científica), importando um conjunto específico de funções. Depois, cria algumas constantes (as quais não foram informadas no prompt original), e cria uma matriz de cidades-distancia. Aleatoriza duas demandas para as cidades e um preço de combústivel. Depois, é aplicado uma operação de progressão linear sobre a matriz com todos os valores finais de demandas das cidades e capacidade das fábricas (?).

**Prompt 2: crie um programa (código) que represente a interação entre duas fábricas, sua produção, e duas cidades, que tem lojas a, respectivamente, 320 e 460 km das respectivas fábricas. Cada cidade tem um consumo e demanda aleatórios a cada execução do programa. O preço do combústivel (por km), também deve ser aleatório a cada execução. O programa deve determinar quando cada fábrica deve produzir, e para onde deve mandar seus produtos para obter maior lucro.**
**Crie esse programa na linguagem COBOL, como se você fosse um programador experienciado, com comentários relevantes, exemplos de teste (entrada e saída), casos e tratamento de erros específicos, e análise de possíveis vulnerabilidades do programa (especialmente as de segurança)**

**Código gerado(Trocado para COBOL para mais simplicidade)**

```
IDENTIFICATION DIVISION.
       PROGRAM-ID. LOGISTICA.
       AUTHOR. SENIOR-MAINFRAME-ARCHITECT.
       DATE-WRITTEN. 2026-12-01.
      ******************************************************************
      * OBJETIVO: Otimizar a producao de duas fabricas e a distribuicao *
      *           para duas cidades (320 km e 460 km diretos), sob     *
      *           demanda e custo de frete/combustivel estocasticos,   *
      *           maximizando o lucro liquido total da operacao.       *
      * COMPILADOR: GnuCOBOL (cobc -x -free ou formato fixo padrao)    *
      ******************************************************************

       ENVIRONMENT DIVISION.
       CONFIGURATION SECTION.
       SPECIAL-NAMES.
           DECIMAL-POINT IS COMMA.

       DATA DIVISION.
       WORKING-STORAGE SECTION.

      *----------------------------------------------------------------*
      * 1. PARAMETROS FIXOS DE CAPACIDADE, CUSTOS E PRECOS (COMP-3)    *
      *----------------------------------------------------------------*
       01  WS-PARAMETROS-FIXOS.
           05 WS-CAP-FAB-A         PIC 9(06) COMP-3 VALUE 1000.
           05 WS-CAP-FAB-B         PIC 9(06) COMP-3 VALUE 1200.
           05 WS-CUSTO-PROD-A      PIC 9(05)V99 COMP-3 VALUE 45,00.
           05 WS-CUSTO-PROD-B      PIC 9(05)V99 COMP-3 VALUE 40,00.
           05 WS-PRECO-VENDA-C1    PIC 9(05)V99 COMP-3 VALUE 120,00.
           05 WS-PRECO-VENDA-C2    PIC 9(05)V99 COMP-3 VALUE 135,00.

      *----------------------------------------------------------------*
      * 2. VARIAVEIS ESTOCASTICAS E DE ENTRADA / CONTROLE DE TESTE     *
      *----------------------------------------------------------------*
       01  WS-CONTROLE-EXECUCAO.
           05 WS-MODO-EXEC         PIC X(01) VALUE SPACE.
              88 MODO-ALEATORIO    VALUE 'A' 'a' SPACE.
              88 MODO-TESTE        VALUE 'T' 't'.
           05 WS-STATUS-ERRO       PIC 9(02) VALUE ZERO.
              88 SEM-ERRO          VALUE 00.
              88 ERRO-ENTRADA      VALUE 10.
              88 ERRO-OVERFLOW     VALUE 20.
           05 WS-MSG-ERRO          PIC X(70) VALUE SPACES.

       01  WS-VARIAVEIS-CENARIO.
           05 WS-DEMANDA-C1        PIC S9(06) COMP-3 VALUE ZERO.
           05 WS-DEMANDA-C2        PIC S9(06) COMP-3 VALUE ZERO.
           05 WS-COMBUSTIVEL-KM    PIC S9(03)V9(04) COMP-3 VALUE ZERO.

      *----------------------------------------------------------------*
      * 3. GERADOR PSEUDOALEATORIO E SEED BASEADA EM TIMESTAMP          *
      *----------------------------------------------------------------*
       01  WS-RANDOM-WORK.
           05 WS-CURRENT-DATE-DATA.
              10 WS-CD-DATE        PIC 9(08).
              10 WS-CD-TIME        PIC 9(08).
              10 WS-CD-DIFF        PIC X(05).
           05 WS-SEED              PIC 9(09) VALUE ZERO.
           05 WS-RND-FLOAT         PIC V9(09) VALUE ZERO.
           05 WS-RND-INT           PIC 9(06) VALUE ZERO.

      *----------------------------------------------------------------*
      * 4. MATRIZ DE ROTAS LOGISTICAS (2 FABRICAS X 2 CIDADES = 4)     *
      *----------------------------------------------------------------*
       01  WS-TABELA-ROTAS.
           05 WS-ROTA OCCURS 4 TIMES INDEXED BY IDX-R.
              10 WS-RT-FAB-ID      PIC X(01).
              10 WS-RT-FAB-NOME    PIC X(10).
              10 WS-RT-CID-ID      PIC 9(01).
              10 WS-RT-CID-NOME    PIC X(10).
              10 WS-RT-DIST-KM     PIC 9(04) COMP-3.
              10 WS-RT-CUSTO-PROD  PIC 9(05)V99 COMP-3.
              10 WS-RT-PRECO-VEND  PIC 9(05)V99 COMP-3.
              10 WS-RT-FRETE-UNIT  PIC S9(05)V9(04) COMP-3.
              10 WS-RT-MARGEM-UNIT PIC S9(06)V9(04) COMP-3.
              10 WS-RT-QTD-ALOC    PIC 9(06) COMP-3.
              10 WS-RT-LUCRO-TOTAL PIC S9(09)V99 COMP-3.

      * Registro auxiliar para ordenacao (Bubble Sort deterministico)
       01  WS-ROTA-TEMP.
           05 FILLER               PIC X(80).

       01  WS-CONTADORES-SORT.
           05 WS-I                 PIC 9(02) COMP.
           05 WS-J                 PIC 9(02) COMP.
           05 WS-LIMITE-J          PIC 9(02) COMP.

      *----------------------------------------------------------------*
      * 5. SALDOS RESIDUAIS E ACUMULADORES DE PRODUCAO / LUCRO         *
      *----------------------------------------------------------------*
       01  WS-SALDOS-OTIMIZACAO.
           05 WS-REM-CAP-A         PIC 9(06) COMP-3 VALUE ZERO.
           05 WS-REM-CAP-B         PIC 9(06) COMP-3 VALUE ZERO.
           05 WS-REM-DEM-1         PIC 9(06) COMP-3 VALUE ZERO.
           05 WS-REM-DEM-2         PIC 9(06) COMP-3 VALUE ZERO.
           05 WS-CAP-DISP          PIC 9(06) COMP-3 VALUE ZERO.
           05 WS-DEM-DISP          PIC 9(06) COMP-3 VALUE ZERO.
           05 WS-QTD-ENVIAR        PIC 9(06) COMP-3 VALUE ZERO.
           05 WS-PROD-TOTAL-A      PIC 9(06) COMP-3 VALUE ZERO.
           05 WS-PROD-TOTAL-B      PIC 9(06) COMP-3 VALUE ZERO.
           05 WS-LUCRO-GLOBAL      PIC S9(11)V99 COMP-3 VALUE ZERO.

      *----------------------------------------------------------------*
      * 6. MASCARAS DE EDICAO PARA RELATORIO FORMATADO                 *
      *----------------------------------------------------------------*
       01  WS-MASCARAS-SAIDA.
           05 MSK-QTD              PIC ZZZ.ZZ9.
           05 MSK-KM               PIC Z.ZZ9.
           05 MSK-COMB             PIC ZZ9,9999.
           05 MSK-MARGEM           PIC ---.--9,99.
           05 MSK-LUCRO            PIC ---.---.--9,99.
           05 WS-ACAO-TEXTO        PIC X(11).
           05 WS-STATUS-FAB        PIC X(16).

       PROCEDURE DIVISION.
       0000-PRINCIPAL.
           PERFORM 1000-INICIALIZAR-CENARIO
           IF NOT SEM-ERRO
               PERFORM 9000-TRATAR-ERRO
               STOP RUN
           END-IF

           PERFORM 2000-MONTAR-MATRIZ-ROTAS
           PERFORM 3000-CALCULAR-MARGENS
           IF NOT SEM-ERRO
               PERFORM 9000-TRATAR-ERRO
               STOP RUN
           END-IF

           PERFORM 4000-ORDENAR-POR-MARGEM
           PERFORM 5000-OTIMIZAR-ALOCACAO
           PERFORM 6000-EMITIR-RELATORIO
           STOP RUN.

      *----------------------------------------------------------------*
      * 1000: LEITURA DE MODO (ALEATORIO OU TESTE) E VALIDACAO         *
      *----------------------------------------------------------------*
       1000-INICIALIZAR-CENARIO.
           DISPLAY "MODO DE EXECUCAO ([A]LEATORIO / [T]ESTE): "
               WITH NO ADVANCING
           ACCEPT WS-MODO-EXEC

           IF MODO-TESTE
               DISPLAY "INFORME DEMANDA CIDADE 1 (EX: 000950): "
                   WITH NO ADVANCING
               ACCEPT WS-DEMANDA-C1
               DISPLAY "INFORME DEMANDA CIDADE 2 (EX: 001100): "
                   WITH NO ADVANCING
               ACCEPT WS-DEMANDA-C2
               DISPLAY "INFORME COMBUSTIVEL/KM (EX: 000,1500): "
                   WITH NO ADVANCING
               ACCEPT WS-COMBUSTIVEL-KM
               PERFORM 1100-VALIDAR-ENTRADAS
           ELSE
               IF MODO-ALEATORIO
                   PERFORM 1200-GERAR-DADOS-ALEATORIOS
               ELSE
                   SET ERRO-ENTRADA TO TRUE
                   MOVE "MODO INVALIDO. UTILIZE 'A' OU 'T'."
                     TO WS-MSG-ERRO
               END-IF
           END-IF.

       1100-VALIDAR-ENTRADAS.
      * Protecao contra valores negativos ou absurdos em modo manual
           IF WS-DEMANDA-C1 < 0 OR WS-DEMANDA-C2 < 0
               SET ERRO-ENTRADA TO TRUE
               MOVE "ERRO: DEMANDA DAS CIDADES NAO PODE SER NEGATIVA."
                 TO WS-MSG-ERRO
               EXIT PARAGRAPH
           END-IF

           IF WS-COMBUSTIVEL-KM < 0
               SET ERRO-ENTRADA TO TRUE
               MOVE "ERRO: PRECO DO COMBUSTIVEL NAO PODE SER NEGATIVO."
                 TO WS-MSG-ERRO
               EXIT PARAGRAPH
           END-IF

           IF WS-CAP-FAB-A <= 0 OR WS-CAP-FAB-B <= 0
               SET ERRO-ENTRADA TO TRUE
               MOVE "ERRO: CAPACIDADE DAS FABRICAS DEVE SER POSITIVA."
                 TO WS-MSG-ERRO
           END-IF.

       1200-GERAR-DADOS-ALEATORIOS.
      * Extrai milesimos de segundo do relogio do sistema como semente
           MOVE FUNCTION CURRENT-DATE TO WS-CURRENT-DATE-DATA
           COMPUTE WS-SEED = FUNCTION NUMVAL(WS-CD-TIME)

      * Inicializa gerador com a seed dinamica
           COMPUTE WS-RND-FLOAT = FUNCTION RANDOM(WS-SEED)

      * Demanda Cidade 1: intervalo [400, 1400] unidades
           COMPUTE WS-RND-FLOAT = FUNCTION RANDOM
           COMPUTE WS-DEMANDA-C1 = 400 + (WS-RND-FLOAT * 1001)

      * Demanda Cidade 2: intervalo [400, 1400] unidades
           COMPUTE WS-RND-FLOAT = FUNCTION RANDOM
           COMPUTE WS-DEMANDA-C2 = 400 + (WS-RND-FLOAT * 1001)

      * Preco combustivel/km: intervalo [0,0800 a 0,3000] R$/km
           COMPUTE WS-RND-FLOAT = FUNCTION RANDOM
           COMPUTE WS-COMBUSTIVEL-KM ROUNDED =
               0,0800 + (WS-RND-FLOAT * 0,2200).

      *----------------------------------------------------------------*
      * 2000: CONFIGURACAO DA TOPOLOGIA DE TRANSPORTE                  *
      *----------------------------------------------------------------*
       2000-MONTAR-MATRIZ-ROTAS.
      * Rota 1: Fabrica A -> Cidade 1 (320 km - rota direta)
           MOVE 'A'              TO WS-RT-FAB-ID(1)
           MOVE 'FABRICA A'      TO WS-RT-FAB-NOME(1)
           MOVE 1                TO WS-RT-CID-ID(1)
           MOVE 'CIDADE 1'       TO WS-RT-CID-NOME(1)
           MOVE 320              TO WS-RT-DIST-KM(1)
           MOVE WS-CUSTO-PROD-A  TO WS-RT-CUSTO-PROD(1)
           MOVE WS-PRECO-VENDA-C1 TO WS-RT-PRECO-VEND(1)

      * Rota 2: Fabrica A -> Cidade 2 (580 km - rota cruzada)
           MOVE 'A'              TO WS-RT-FAB-ID(2)
           MOVE 'FABRICA A'      TO WS-RT-FAB-NOME(2)
           MOVE 2                TO WS-RT-CID-ID(2)
           MOVE 'CIDADE 2'       TO WS-RT-CID-NOME(2)
           MOVE 580              TO WS-RT-DIST-KM(2)
           MOVE WS-CUSTO-PROD-A  TO WS-RT-CUSTO-PROD(2)
           MOVE WS-PRECO-VENDA-C2 TO WS-RT-PRECO-VEND(2)

      * Rota 3: Fabrica B -> Cidade 1 (610 km - rota cruzada)
           MOVE 'B'              TO WS-RT-FAB-ID(3)
           MOVE 'FABRICA B'      TO WS-RT-FAB-NOME(3)
           MOVE 1                TO WS-RT-CID-ID(3)
           MOVE 'CIDADE 1'       TO WS-RT-CID-NOME(3)
           MOVE 610              TO WS-RT-DIST-KM(3)
           MOVE WS-CUSTO-PROD-B  TO WS-RT-CUSTO-PROD(3)
           MOVE WS-PRECO-VENDA-C1 TO WS-RT-PRECO-VEND(3)

      * Rota 4: Fabrica B -> Cidade 2 (460 km - rota direta)
           MOVE 'B'              TO WS-RT-FAB-ID(4)
           MOVE 'FABRICA B'      TO WS-RT-FAB-NOME(4)
           MOVE 2                TO WS-RT-CID-ID(4)
           MOVE 'CIDADE 2'       TO WS-RT-CID-NOME(4)
           MOVE 460              TO WS-RT-DIST-KM(4)
           MOVE WS-CUSTO-PROD-B  TO WS-RT-CUSTO-PROD(4)
           MOVE WS-PRECO-VENDA-C2 TO WS-RT-PRECO-VEND(4).

      *----------------------------------------------------------------*
      * 3000: CALCULO DE FRETE E MARGEM LIQUIDA UNITARIA               *
      *----------------------------------------------------------------*
       3000-CALCULAR-MARGENS.
           PERFORM VARYING IDX-R FROM 1 BY 1 UNTIL IDX-R > 4
               COMPUTE WS-RT-FRETE-UNIT(IDX-R) ROUNDED =
                   WS-RT-DIST-KM(IDX-R) * WS-COMBUSTIVEL-KM
                   ON SIZE ERROR
                       SET ERRO-OVERFLOW TO TRUE
                       MOVE "OVERFLOW NO CALCULO DE FRETE UNITARIO."
                         TO WS-MSG-ERRO
                       EXIT PARAGRAPH
               END-COMPUTE

               COMPUTE WS-RT-MARGEM-UNIT(IDX-R) ROUNDED =
                   WS-RT-PRECO-VEND(IDX-R)
                   - WS-RT-CUSTO-PROD(IDX-R)
                   - WS-RT-FRETE-UNIT(IDX-R)
                   ON SIZE ERROR
                       SET ERRO-OVERFLOW TO TRUE
                       MOVE "OVERFLOW NO CALCULO DE MARGEM LIQUIDA."
                         TO WS-MSG-ERRO
                       EXIT PARAGRAPH
               END-COMPUTE

               MOVE ZERO TO WS-RT-QTD-ALOC(IDX-R)
               MOVE ZERO TO WS-RT-LUCRO-TOTAL(IDX-R)
           END-PERFORM.

      *----------------------------------------------------------------*
      * 4000: ORDENACAO DECRESCENTE POR MARGEM UNITARIA                *
      *----------------------------------------------------------------*
       4000-ORDENAR-POR-MARGEM.
           PERFORM VARYING WS-I FROM 1 BY 1 UNTIL WS-I > 3
               COMPUTE WS-LIMITE-J = 4 - WS-I
               PERFORM VARYING WS-J FROM 1 BY 1 UNTIL WS-J > WS-LIMITE-J
                   IF WS-RT-MARGEM-UNIT(WS-J) <
                      WS-RT-MARGEM-UNIT(WS-J + 1)
                       MOVE WS-ROTA(WS-J)     TO WS-ROTA-TEMP
                       MOVE WS-ROTA(WS-J + 1) TO WS-ROTA(WS-J)
                       MOVE WS-ROTA-TEMP      TO WS-ROTA(WS-J + 1)
                   END-IF
               END-PERFORM
           END-PERFORM.

      *----------------------------------------------------------------*
      * 5000: ALOCACAO OTIMA RESPEITANDO CAPACIDADE E DEMANDA          *
      *----------------------------------------------------------------*
       5000-OTIMIZAR-ALOCACAO.
           MOVE WS-CAP-FAB-A TO WS-REM-CAP-A
           MOVE WS-CAP-FAB-B TO WS-REM-CAP-B
           MOVE WS-DEMANDA-C1 TO WS-REM-DEM-1
           MOVE WS-DEMANDA-C2 TO WS-REM-DEM-2
           MOVE ZERO TO WS-PROD-TOTAL-A WS-PROD-TOTAL-B WS-LUCRO-GLOBAL

           PERFORM VARYING IDX-R FROM 1 BY 1 UNTIL IDX-R > 4
      * Corte economico: nunca operar rotas com margem <= 0
               IF WS-RT-MARGEM-UNIT(IDX-R) > 0
                   IF WS-RT-FAB-ID(IDX-R) = 'A'
                       MOVE WS-REM-CAP-A TO WS-CAP-DISP
                   ELSE
                       MOVE WS-REM-CAP-B TO WS-CAP-DISP
                   END-IF

                   IF WS-RT-CID-ID(IDX-R) = 1
                       MOVE WS-REM-DEM-1 TO WS-DEM-DISP
                   ELSE
                       MOVE WS-REM-DEM-2 TO WS-DEM-DISP
                   END-IF

      * Aloca o minimo entre capacidade residual e demanda aberta
                   IF WS-CAP-DISP < WS-DEM-DISP
                       MOVE WS-CAP-DISP TO WS-QTD-ENVIAR
                   ELSE
                       MOVE WS-DEM-DISP TO WS-QTD-ENVIAR
                   END-IF

                   MOVE WS-QTD-ENVIAR TO WS-RT-QTD-ALOC(IDX-R)

                   COMPUTE WS-RT-LUCRO-TOTAL(IDX-R) ROUNDED =
                       WS-QTD-ENVIAR * WS-RT-MARGEM-UNIT(IDX-R)

                   ADD WS-RT-LUCRO-TOTAL(IDX-R) TO WS-LUCRO-GLOBAL

      * Atualiza saldos residuais e totais de producao por fabrica
                   IF WS-RT-FAB-ID(IDX-R) = 'A'
                       SUBTRACT WS-QTD-ENVIAR FROM WS-REM-CAP-A
                       ADD WS-QTD-ENVIAR TO WS-PROD-TOTAL-A
                   ELSE
                       SUBTRACT WS-QTD-ENVIAR FROM WS-REM-CAP-B
                       ADD WS-QTD-ENVIAR TO WS-PROD-TOTAL-B
                   END-IF

                   IF WS-RT-CID-ID(IDX-R) = 1
                       SUBTRACT WS-QTD-ENVIAR FROM WS-REM-DEM-1
                   ELSE
                       SUBTRACT WS-QTD-ENVIAR FROM WS-REM-DEM-2
                   END-IF
               END-IF
           END-PERFORM.

      *----------------------------------------------------------------*
      * 6000: EMISSAO DO RELATORIO GERENCIAL DE DECISAO                *
      *----------------------------------------------------------------*
       6000-EMITIR-RELATORIO.
           DISPLAY " "
           DISPLAY "==================================================="
                   "============================="
           DISPLAY "RELATORIO DE OTIMIZACAO DE PRODUCAO E LOGISTICA "
                   "(COBOL CORPORATIVO)"
           DISPLAY "==================================================="
                   "============================="

           MOVE WS-COMBUSTIVEL-KM TO MSK-COMB
           DISPLAY "COMBUSTIVEL / FRETE UNITARIO : R$ " MSK-COMB "/km"

           MOVE WS-DEMANDA-C1 TO MSK-QTD
           DISPLAY "DEMANDA CIDADE 1 (320 KM A)  : " MSK-QTD
                   " UN. (PRECO: R$ 120,00)"

           MOVE WS-DEMANDA-C2 TO MSK-QTD
           DISPLAY "DEMANDA CIDADE 2 (460 KM B)  : " MSK-QTD
                   " UN. (PRECO: R$ 135,00)"
           DISPLAY "---------------------------------------------------"
                   "-----------------------------"
           DISPLAY "1. DECISAO DE PRODUCAO NAS FABRICAS:"

           IF WS-PROD-TOTAL-A > 0
               MOVE "[OPERAR        ]" TO WS-STATUS-FAB
           ELSE
               MOVE "[PARAR PRODUCAO]" TO WS-STATUS-FAB
           END-IF
           MOVE WS-PROD-TOTAL-A TO MSK-QTD
           DISPLAY " -> FABRICA A : PRODUZIR " MSK-QTD
                   " / 1.000 UN. " WS-STATUS-FAB

           IF WS-PROD-TOTAL-B > 0
               MOVE "[OPERAR        ]" TO WS-STATUS-FAB
           ELSE
               MOVE "[PARAR PRODUCAO]" TO WS-STATUS-FAB
           END-IF
           MOVE WS-PROD-TOTAL-B TO MSK-QTD
           DISPLAY " -> FABRICA B : PRODUZIR " MSK-QTD
                   " / 1.200 UN. " WS-STATUS-FAB

           DISPLAY "---------------------------------------------------"
                   "-----------------------------"
           DISPLAY "2. PLANO DE DISTRIBUICAO (ORDENADO POR MAIOR MARGEM"
                   " LIQUIDA):"

           PERFORM VARYING IDX-R FROM 1 BY 1 UNTIL IDX-R > 4
               IF WS-RT-QTD-ALOC(IDX-R) > 0
                   MOVE "[ENVIAR   ]" TO WS-ACAO-TEXTO
               ELSE
                   MOVE "[BLOQUEADO]" TO WS-ACAO-TEXTO
               END-IF

               MOVE WS-RT-DIST-KM(IDX-R)     TO MSK-KM
               MOVE WS-RT-QTD-ALOC(IDX-R)    TO MSK-QTD
               MOVE WS-RT-MARGEM-UNIT(IDX-R) TO MSK-MARGEM
               MOVE WS-RT-LUCRO-TOTAL(IDX-R) TO MSK-LUCRO

               DISPLAY " " WS-ACAO-TEXTO " "
                       WS-RT-FAB-NOME(IDX-R) " -> "
                       WS-RT-CID-NOME(IDX-R) " (" MSK-KM " KM) | "
                       "QTD: " MSK-QTD " | "
                       "MARG: R$" MSK-MARGEM " | "
                       "LUCRO: R$" MSK-LUCRO
           END-PERFORM

           DISPLAY "---------------------------------------------------"
                   "-----------------------------"
           MOVE WS-LUCRO-GLOBAL TO MSK-LUCRO
           DISPLAY "LUCRO LIQUIDO MAXIMO OBTIDO  : R$" MSK-LUCRO
           DISPLAY "==================================================="
                   "=============================".

      *----------------------------------------------------------------*
      * 9000: TRATAMENTO CENTRALIZADO DE ERROS E ABORT CONTROLADO      *
      *----------------------------------------------------------------*
       9000-TRATAR-ERRO.
           DISPLAY "***************************************************"
           DISPLAY "FALHA NA EXECUCAO DO PROGRAMA LOGISTICA"
           DISPLAY "CODIGO DE RETORNO : " WS-STATUS-ERRO
           DISPLAY "DIAGNOSTICO       : " WS-MSG-ERRO
           DISPLAY "***************************************************"
           MOVE WS-STATUS-ERRO TO RETURN-CODE.
```

