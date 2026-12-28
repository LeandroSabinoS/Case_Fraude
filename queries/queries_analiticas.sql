-- CONTEXTO
-- A lideranca precisa decidir onde deve dar prioridade: treinar novo modelo, apertar regras de negocio, revisao manual, etc


-- PANORAMA
-- Total de transacoes, Nº de Fraudes, Taxa de Fraude (%), Valor Exposto

SELECT 
  COUNT(*) AS total_transacoes,
  SUM(fraude) AS total_fraudes,
  ROUND( SUM(fraude) / COUNT(*), 2) AS taxa_fraude,
  ROUND( SUM(
    CASE
      WHEN fraude=1 THEN valor_compra
      END
    ),2) AS valor_exposto,

    ROUND( AVG(
    CASE
      WHEN fraude=1 THEN valor_compra
      END
    ),2) AS ticket_medio_fraude,

    ROUND( AVG(valor_compra), 2) AS ticket_medio_geral
  
FROM estudos-351722.capstone_fraude.abt_fraude;



-- Concentracao da Fraude por: Pais e Regiao

SELECT 
  COUNT(*) AS qtd_transacoes,
  ROUND(100 * AVG(a.fraude),2) AS perc_medio_fraudes,
  p.nome_pais,
  p.regiao,
  ROUND(SUM(
    CASE
      WHEN a.fraude=1 THEN a.valor_compra 
      END),2) AS valor_exposto

FROM estudos-351722.capstone_fraude.abt_fraude AS a
INNER JOIN estudos-351722.capstone_fraude.dim_paises AS p
  ON a.pais = p.sigla_pais

GROUP BY p.nome_pais, p.regiao
HAVING COUNT(*) > 1000
ORDER BY ROUND(SUM( CASE WHEN a.fraude=1 THEN a.valor_compra END),2) DESC;



-- Avaliacao do RISCO X REALIDADE

SELECT 
  c.nivel_risco_categoria,
  COUNT(*) AS qtd_transacoes,
  ROUND( 100 * AVG(a.fraude), 2) AS pct_taxa_fraude
  

FROM estudos-351722.capstone_fraude.abt_fraude AS a
INNER JOIN estudos-351722.capstone_fraude.dim_categorias AS c
  ON a.categoria_produto = c.id_categoria

GROUP BY c.nivel_risco_categoria
ORDER BY pct_taxa_fraude DESC;


-- Avaliacao da taxa de fraude por faixas de valores

SELECT 
  CASE
    WHEN valor_compra < 100 THEN '1 - Ate 100'
    WHEN valor_compra < 500 THEN '2 - Entre 100 e 500'
    WHEN valor_compra >= 500 THEN '3 - Acima de 500'
    ELSE '4 - Valor NULL'
    END AS faixa_valores,

  COUNT(*) AS qtd_transacoes,
  ROUND(100*AVG(fraude), 2) AS pct_taxa_fraude

FROM estudos-351722.capstone_fraude.abt_fraude
GROUP BY faixa_valores;



-- Comparando as faixas de valores com o valor exposto de fraude

WITH base AS(
SELECT 
  CASE
    WHEN valor_compra < 100 THEN '1 - Ate 100'
    WHEN valor_compra < 500 THEN '2 - Entre 100 e 500'
    WHEN valor_compra >= 500 THEN '3 - Acima de 500'
    ELSE '4 - Valor NULL'
    END AS faixa_valores,

  fraude,
  valor_compra

FROM estudos-351722.capstone_fraude.abt_fraude
)

SELECT
  faixa_valores,
  COUNT(*) AS qtd_transacoes,
  SUM(fraude) AS qtd_fraudes,
  ROUND(100* SUM(fraude)/COUNT(*), 2) AS taxa_fraude_pct,
  ROUND(100* SUM(fraude)/ SUM( SUM(fraude) ) OVER() , 2) AS pct_dos_casos, -- perc daquela faixa de valores em cima de todos os casos,
  ROUND( SUM( CASE WHEN fraude = 1 THEN valor_compra END), 2) AS valor_exposto,
  ROUND( 100 * SUM( CASE WHEN fraude = 1 THEN valor_compra END)
          / SUM(SUM( CASE WHEN fraude = 1 THEN valor_compra END)) OVER ()
          ,2) AS perc_valor_exposto, -- perc valor exposto da faixa em relacao a todos os casos(faixas)

  ROUND( SAFE_DIVIDE(SUM(CASE WHEN fraude = 1 THEN valor_compra END), SUM(fraude)), 2) AS perda_media_por_fraude

FROM base
GROUP BY faixa_valores
ORDER BY faixa_valores;



-- Analisar se o Score do Modelo consegue segmentar de forma apropriada o que é realmente fraude de uma nao-fraude

WITH faixas AS(
  SELECT 
    fraude,
    NTILE(10) OVER( ORDER BY score_fraude_modelo ) AS decil
  FROM estudos-351722.capstone_fraude.abt_fraude
)

SELECT
  decil,
  COUNT(*) AS qtd_transacoes,
  ROUND( 100* SUM(fraude)/COUNT(*), 2) AS pct_fraudes

FROM faixas
GROUP BY decil
ORDER BY decil ASC