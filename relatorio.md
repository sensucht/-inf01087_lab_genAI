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

Primeiramente, são importados algumas bibliotecas necessárias. Random possibilita gerar numeros "aleatórios", enquanto numpy permite adicionar arrays e matrizes multidimensionais e operações com esses elementos, scipy.optmize é um escopo limitado de scipy (biblioteca para computação científica), importando um conjunto específico de funções. Depois, cria algumas constantes (as quais não foram informadas no prompt original), e cria uma matriz de cidades-distancia. Aleatoriza duas demandas para as cidades e um preço de combústivel.

**Prompt 2: crie um programa (código) que represente a interação entre duas fábricas, sua produção, e duas cidades, que tem lojas a, respectivamente, 320 e 460 km das respectivas fábricas. Cada cidade tem um consumo e demanda aleatórios a cada execução do programa. O preço do combústivel (por km), também deve ser aleatório a cada execução. O programa deve determinar quando cada fábrica deve produzir, e para onde deve mandar seus produtos para obter maior lucro.**
**Crie esse programa na linguagem ABAP, como se você fosse um programador experienciado, com comentários relevantes, exemplos de teste (entrada e saída), casos e tratamento de erros específicos, e análise de possíveis vulnerabilidades do programa (especialmente as de segurança)**

**Código gerado(ABAP)**

```
*&---------------------------------------------------------------------*
*& Report Z_LOGISTICA_OTIMIZACAO
*&---------------------------------------------------------------------*
*& Autor:       Senior ABAP Architect
*& Data:        01.12.2026
*& Descrição:   Otimização de produção e distribuição logística entre
*&              duas fábricas e duas cidades com demanda e frete
*&              estocásticos, visando maximização de lucro líquido.
*&---------------------------------------------------------------------*
REPORT z_logistica_otimizacao.

*----------------------------------------------------------------------*
* Definição de Exceções Customizadas (Class-Based Exceptions)
*----------------------------------------------------------------------*
CLASS lcx_logistics_error DEFINITION INHERITING FROM cx_static_check.
  PUBLIC SECTION.
    DATA mv_msg TYPE string READ-ONLY.
    METHODS constructor IMPORTING iv_msg TYPE string.
ENDCLASS.

CLASS lcx_logistics_error IMPLEMENTATION.
  METHOD constructor.
    super->constructor( ).
    mv_msg = iv_msg.
  ENDMETHOD.
ENDCLASS.

*----------------------------------------------------------------------*
* Tela de Seleção (Parâmetros Base e Modo de Teste)
*----------------------------------------------------------------------*
SELECTION-SCREEN BEGIN OF BLOCK b1 WITH FRAME TITLE TEXT-001.
  PARAMETERS: p_capa TYPE i DEFAULT 1000 OBLIGATORY,  " Capacidade Fábrica A (un)
              p_capb TYPE i DEFAULT 1200 OBLIGATORY,  " Capacidade Fábrica B (un)
              p_csta TYPE p DECIMALS 2 DEFAULT '45.00' OBLIGATORY, " Custo Prod. A
              p_cstb TYPE p DECIMALS 2 DEFAULT '40.00' OBLIGATORY, " Custo Prod. B
              p_prc1 TYPE p DECIMALS 2 DEFAULT '120.00' OBLIGATORY," Preço Venda Cid. 1
              p_prc2 TYPE p DECIMALS 2 DEFAULT '135.00' OBLIGATORY." Preço Venda Cid. 2
SELECTION-SCREEN END OF BLOCK b1.

SELECTION-SCREEN BEGIN OF BLOCK b2 WITH FRAME TITLE TEXT-002.
  PARAMETERS: p_test AS CHECKBOX USER-COMMAND tst, " Modo Determinístico (Teste)
              p_dem1 TYPE i DEFAULT 950  MODIF ID tst,
              p_dem2 TYPE i DEFAULT 1100 MODIF ID tst,
              p_fuel TYPE p DECIMALS 4 DEFAULT '0.1500' MODIF ID tst.
SELECTION-SCREEN END OF BLOCK b2.

AT SELECTION-SCREEN OUTPUT.
  " Controle dinâmico de UI: exibe campos manuais apenas se modo teste estiver ativo
  LOOP AT SCREEN.
    IF screen-group1 = 'TST'.
      screen-active = COND #( WHEN p_test = abap_true THEN 1 ELSE 0 ).
      MODIFY SCREEN.
    ENDIF.
  ENDLOOP.

*----------------------------------------------------------------------*
* Classe Principal de Domínio e Otimização Logística
*----------------------------------------------------------------------*
CLASS lcl_logistics_optimizer DEFINITION FINAL.
  PUBLIC SECTION.
    TYPES:
      BEGIN OF ty_route,
        factory_id   TYPE char1,
        factory_name TYPE string,
        city_id      TYPE numc1,
        city_name    TYPE string,
        distance_km  TYPE i,
        unit_cost    TYPE decfloat34,
        unit_price   TYPE decfloat34,
        freight_unit TYPE decfloat34,
        unit_margin  TYPE decfloat34,
        allocated_qy TYPE i,
        total_profit TYPE decfloat34,
      END OF ty_route,
      tt_routes TYPE STANDARD TABLE OF ty_route WITH EMPTY KEY.

    METHODS:
      constructor
        IMPORTING
          iv_cap_a    TYPE i
          iv_cap_b    TYPE i
          iv_cost_a   TYPE decfloat34
          iv_cost_b   TYPE decfloat34
          iv_price_1  TYPE decfloat34
          iv_price_2  TYPE decfloat34
          iv_testmode TYPE abap_bool DEFAULT abap_false
          iv_t_dem1   TYPE i OPTIONAL
          iv_t_dem2   TYPE i OPTIONAL
          iv_t_fuel   TYPE decfloat34 OPTIONAL
        RAISING
          lcx_logistics_error,

      execute_optimization
        RAISING
          lcx_logistics_error,

      display_results.

  PRIVATE SECTION.
    DATA:
      mv_cap_a        TYPE i,
      mv_cap_b        TYPE i,
      mv_cost_a       TYPE decfloat34,
      mv_cost_b       TYPE decfloat34,
      mv_price_1      TYPE decfloat34,
      mv_price_2      TYPE decfloat34,
      mv_dem_1        TYPE i,
      mv_dem_2        TYPE i,
      mv_fuel_per_km  TYPE decfloat34,
      mv_total_profit TYPE decfloat34,
      mt_routes       TYPE tt_routes.

    METHODS:
      validate_inputs
        RAISING
          lcx_logistics_error,
      generate_stochastic_parameters
        RAISING
          lcx_logistics_error,
      build_and_solve_matrix
        RAISING
          lcx_logistics_error.
ENDCLASS.

CLASS lcl_logistics_optimizer IMPLEMENTATION.

  METHOD constructor.
    mv_cap_a   = iv_cap_a.
    mv_cap_b   = iv_cap_b.
    mv_cost_a  = iv_cost_a.
    mv_cost_b  = iv_cost_b.
    mv_price_1 = iv_price_1.
    mv_price_2 = iv_price_2.

    validate_inputs( ).

    IF iv_testmode = abap_true.
      IF iv_t_dem1 < 0 OR iv_t_dem2 < 0 OR iv_t_fuel < 0.
        RAISE EXCEPTION NEW lcx_logistics_error(
          iv_msg = 'Parâmetros de teste não podem conter valores negativos.' ).
      ENDIF.
      mv_dem_1       = iv_t_dem1.
      mv_dem_2       = iv_t_dem2.
      mv_fuel_per_km = iv_t_fuel.
    ELSE.
      generate_stochastic_parameters( ).
    ENDIF.
  ENDMETHOD.

  METHOD validate_inputs.
    " Proteção contra parâmetros inválidos ou zero que inviabilizam a operação
    IF mv_cap_a <= 0 OR mv_cap_b <= 0.
      RAISE EXCEPTION NEW lcx_logistics_error(
        iv_msg = 'A capacidade de produção das fábricas deve ser maior que zero.' ).
    ENDIF.

    IF mv_cost_a < 0 OR mv_cost_b < 0 OR mv_price_1 <= 0 OR mv_price_2 <= 0.
      RAISE EXCEPTION NEW lcx_logistics_error(
        iv_msg = 'Custos não podem ser negativos e preços de venda devem ser positivos.' ).
    ENDIF.
  ENDMETHOD.

  METHOD generate_stochastic_parameters.
    " Utiliza gerador pseudoaleatório nativo com seed baseada em timestamp de alta precisão
    DATA(lv_seed) = cl_abap_random=>seed( ).

    " Demanda aleatória entre 400 e 1400 unidades por cidade
    DATA(lo_rnd_dem) = cl_abap_random_int=>create( seed = lv_seed min = 400 max = 1400 ).
    mv_dem_1 = lo_rnd_dem->get_next( ).
    mv_dem_2 = lo_rnd_dem->get_next( ).

    " Preço de combustível/frete unitário por km entre R$ 0.0800 e R$ 0.3000
    " Nota: multiplicado por 10000 para gerar inteiro e depois dividido para precisão decimal
    DATA(lo_rnd_fuel) = cl_abap_random_int=>create( seed = lv_seed + 1 min = 800 max = 3000 ).
    mv_fuel_per_km = CONV decfloat34( lo_rnd_fuel->get_next( ) ) / 10000.
  ENDMETHOD.

  METHOD execute_optimization.
    build_and_solve_matrix( ).
  ENDMETHOD.

  METHOD build_and_solve_matrix.
    " Definição da topologia logística:
    " Fábrica A <-> Cidade 1 = 320 km (rota direta) | Cidade 2 = 580 km (rota cruzada)
    " Fábrica B <-> Cidade 2 = 460 km (rota direta) | Cidade 1 = 610 km (rota cruzada)
    mt_routes = VALUE #(
      ( factory_id = 'A' factory_name = 'Fábrica A' city_id = '1' city_name = 'Cidade 1'
        distance_km = 320 unit_cost = mv_cost_a unit_price = mv_price_1 )
      ( factory_id = 'A' factory_name = 'Fábrica A' city_id = '2' city_name = 'Cidade 2'
        distance_km = 580 unit_cost = mv_cost_a unit_price = mv_price_2 )
      ( factory_id = 'B' factory_name = 'Fábrica B' city_id = '1' city_name = 'Cidade 1'
        distance_km = 610 unit_cost = mv_cost_b unit_price = mv_price_1 )
      ( factory_id = 'B' factory_name = 'Fábrica B' city_id = '2' city_name = 'Cidade 2'
        distance_km = 460 unit_cost = mv_cost_b unit_price = mv_price_2 )
    ).

    " 1. Cálculo da margem líquida unitária por rota
    LOOP AT mt_routes ASSIGNING FIELD-SYMBOL(<ls_route>).
      TRY.
          <ls_route>-freight_unit = <ls_route>-distance_km * mv_fuel_per_km.
          <ls_route>-unit_margin  = <ls_route>-unit_price - <ls_route>-unit_cost - <ls_route>-freight_unit.
        CATCH cx_sy_arithmetic_overflow INTO DATA(lx_ovf).
          RAISE EXCEPTION NEW lcx_logistics_error(
            iv_msg = |Overflow aritmético ao calcular margem: { lx_ovf->get_text( ) }| ).
      ENDTRY.
    ENDLOOP.

    " 2. Ordenação decrescente pela margem unitária (Priorização de lucro marginal)
    SORT mt_routes BY unit_margin DESCENDING.

    " 3. Alocação respeitando restrições de capacidade e demanda
    DATA(lv_rem_cap_a) = mv_cap_a.
    DATA(lv_rem_cap_b) = mv_cap_b.
    DATA(lv_rem_dem_1) = mv_dem_1.
    DATA(lv_rem_dem_2) = mv_dem_2.

    mv_total_profit = 0.

    LOOP AT mt_routes ASSIGNING <ls_route>.
      " Regra de corte: nunca produzir/enviar se a margem for negativa ou zero
      IF <ls_route>-unit_margin <= 0.
        <ls_route>-allocated_qy = 0.
        <ls_route>-total_profit = 0.
        CONTINUE.
      ENDIF.

      DATA(lv_avail_cap) = COND i( WHEN <ls_route>-factory_id = 'A' THEN lv_rem_cap_a ELSE lv_rem_cap_b ).
      DATA(lv_avail_dem) = COND i( WHEN <ls_route>-city_id    = '1' THEN lv_rem_dem_1 ELSE lv_rem_dem_2 ).

      " O volume ótimo da rota é o mínimo entre capacidade residual e demanda não atendida
      DATA(lv_alloc) = nmin( val1 = lv_avail_cap val2 = lv_avail_dem ).

      <ls_route>-allocated_qy = lv_alloc.
      <ls_route>-total_profit = lv_alloc * <ls_route>-unit_margin.
      mv_total_profit += <ls_route>-total_profit.

      " Atualiza saldos residuais
      IF <ls_route>-factory_id = 'A'.
        lv_rem_cap_a -= lv_alloc.
      ELSE.
        lv_rem_cap_b -= lv_alloc.
      ENDIF.

      IF <ls_route>-city_id = '1'.
        lv_rem_dem_1 -= lv_alloc.
      ELSE.
        lv_rem_dem_2 -= lv_alloc.
      ENDIF.
    ENDLOOP.

    " Reordena por Fábrica e Cidade para apresentação limpa no relatório
    SORT mt_routes BY factory_id ASCENDING city_id ASCENDING.
  ENDMETHOD.

  METHOD display_results.
    " Cálculo de totais consolidados por fábrica
    DATA(lv_prod_a) = REDUCE i( INIT sum = 0 FOR r IN mt_routes WHERE ( factory_id = 'A' ) NEXT sum = sum + r-allocated_qy ).
    DATA(lv_prod_b) = REDUCE i( INIT sum = 0 FOR r IN mt_routes WHERE ( factory_id = 'B' ) NEXT sum = sum + r-allocated_qy ).

    WRITE: / '================================================================================'.
    WRITE: / 'RELATÓRIO DE OTIMIZAÇÃO DE PRODUÇÃO E LOGÍSTICA (ABAP)'.
    WRITE: / '================================================================================'.
    WRITE: / |Combustível / Frete Unitário : R$ { mv_fuel_per_km DECIMALS = 4 } / km|.
    WRITE: / |Demanda Cidade 1            : { mv_dem_1 } un. (Preço Venda: R$ { mv_price_1 DECIMALS = 2 })|.
    WRITE: / |Demanda Cidade 2            : { mv_dem_2 } un. (Preço Venda: R$ { mv_price_2 DECIMALS = 2 })|.
    ULINE.

    WRITE: / '1. DECISÃO DE PRODUÇÃO NAS FÁBRICAS:'.
    WRITE: / | -> Fábrica A : Produzir { lv_prod_a } / { mv_cap_a } un. | &
             |(Status: { COND string( WHEN lv_prod_a > 0 THEN 'OPERAR' ELSE 'PARAR PRODUÇÃO' ) })|.
    WRITE: / | -> Fábrica B : Produzir { lv_prod_b } / { mv_cap_b } un. | &
             |(Status: { COND string( WHEN lv_prod_b > 0 THEN 'OPERAR' ELSE 'PARAR PRODUÇÃO' ) })|.
    ULINE.

    WRITE: / '2. PLANO DE DISTRIBUIÇÃO E MARGENS POR ROTA:'.
    LOOP AT mt_routes INTO DATA(ls_r).
      DATA(lv_action) = COND string( WHEN ls_r-allocated_qy > 0 THEN '[ENVIAR    ]' ELSE '[BLOQUEADO ]' ).
      WRITE: / | { lv_action } { ls_r-factory_name } -> { ls_r-city_name } ({ ls_r-distance_km } km) | &
               || Qtd: { ls_r-allocated_qy WIDTH = 5 } un. | &
               || Margem Unit: R$ { ls_r-unit_margin DECIMALS = 2 WIDTH = 7 } | &
               || Lucro Rota: R$ { ls_r-total_profit DECIMALS = 2 WIDTH = 10 }|.
    ENDLOOP.
    ULINE.

    WRITE: / |LUCRO LÍQUIDO MÁXIMO OBTIDO: R$ { mv_total_profit DECIMALS = 2 }|.
    WRITE: / '================================================================================'.
  ENDMETHOD.

ENDCLASS.

*----------------------------------------------------------------------*
* Bloco Principal de Execução (Entry Point)
*----------------------------------------------------------------------*
START-OF-SELECTION.
  " Verificação explícita de autorização antes de processar lógica de negócios
  AUTHORITY-CHECK OBJECT 'S_TCODE' ID 'TCD' FIELD sy-tcode.
  IF sy-subrc <> 0.
    MESSAGE 'Sem autorização para executar esta transação.' TYPE 'E'.
  ENDIF.

  TRY.
      DATA(lo_optimizer) = NEW lcl_logistics_optimizer(
        iv_cap_a    = p_capa
        iv_cap_b    = p_capb
        iv_cost_a   = p_csta
        iv_cost_b   = p_cstb
        iv_price_1  = p_prc1
        iv_price_2  = p_prc2
        iv_testmode = p_test
        iv_t_dem1   = p_dem1
        iv_t_dem2   = p_dem2
        iv_t_fuel   = p_fuel
      ).

      lo_optimizer->execute_optimization( ).
      lo_optimizer->display_results( ).

    CATCH lcx_logistics_error INTO DATA(lx_err).
      MESSAGE lx_err->mv_msg TYPE 'E'.
    CATCH cx_root INTO DATA(lx_unexpected).
      MESSAGE |Erro inesperado do sistema: { lx_unexpected->get_text( ) }| TYPE 'E'.
  ENDTRY.
```

