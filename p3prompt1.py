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