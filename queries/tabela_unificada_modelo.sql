-- Projeto de Fraude

-- Objetivo: Criar um modelo para prever fraude

-- Tabelas disponiveis:
-- dim_categorias: id_categoria, departamento, nivel_risco_categoria, requer_doc_adicional, ativo
-- dim_paises: sigla_pais, nome_pais, regiao, moeda_local, locale, ativo
-- scores_comportamentais: id_transacao, score_1, score_2, score_4, score_5, score_7, dt_calculo_score, versao_modelo_comportamental
-- scores_financeiros: id_transacao, score_3, score_6, score_9, score_10, moeda_calculo, recalculado
-- scores_modelo: id_transacao, score_8, score_fraude_modelo, fraude, experimento, threshold_decisao
-- transacoes: id_transacao, data_compra, valor_compra, pais, produto, categoria_produto, entrega_doc_1, entrega_doc_2, entrega_doc_3, canal_venda, is_teste, versao_api


--   SELECAO DE COLUNAS
-- transacoes: id_transacao, data_compra, valor_compra, pais, produto, categoria_produto, entrega_doc_1, entrega_doc_2, entrega_doc_3
-- scores_comportamentais: score_1, score_2, score_4, score_5, score_7
-- scores_financeiros: score_3, score_6, score_9, score_10
-- scores_modelo: score_8, score_fraude_modelo, fraude

CREATE OR REPLACE TABLE estudos-351722.capstone_fraude.abt_fraude AS (
  SELECT
        t.id_transacao,

        t.data_compra,
        t.valor_compra,
        t.pais,
        t.produto,
        t.categoria_produto,

        t.entrega_doc_1,
        t.entrega_doc_2,
        t.entrega_doc_3,

        sm.score_8 AS modelo,
        sm.score_fraude_modelo,
        sm.fraude,

        sc.score_1 AS compor_1,
        sc.score_2 AS compor_2,
        sc.score_4 AS compor_3, 
        sc.score_5 AS compor_4,
        sc.score_7 AS compor_5,

        sf.score_3 AS finan_1,
        sf.score_6 AS finan_2,
        sf.score_9 AS finan_3,
        sf.score_10 AS finan_4

  FROM estudos-351722.capstone_fraude.transacoes AS t

  INNER JOIN estudos-351722.capstone_fraude.scores_comportamentais AS sc     
    ON sc.id_transacao = t.id_transacao

  INNER JOIN estudos-351722.capstone_fraude.scores_financeiros AS sf
    ON sf.id_transacao = t.id_transacao

  INNER JOIN estudos-351722.capstone_fraude.scores_modelo AS sm
    ON sm.id_transacao = t.id_transacao

  WHERE t.is_teste = 0
)