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