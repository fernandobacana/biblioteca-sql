-- =========================================================
-- Views: consultas que a biblioteca usaria todo dia
-- =========================================================

-- situação de cada livro no acervo
CREATE OR REPLACE VIEW vw_acervo AS
SELECT l.id_livro,
       l.titulo,
       l.categoria,
       COUNT(ex.id_exemplar) AS exemplares,
       COUNT(ex.id_exemplar) FILTER (WHERE ex.situacao = 'disponivel') AS disponiveis
FROM livro l
LEFT JOIN exemplar ex ON ex.id_livro = l.id_livro
GROUP BY l.id_livro, l.titulo, l.categoria;


-- empréstimos que ainda não voltaram, já com o status do prazo
CREATE OR REPLACE VIEW vw_emprestimos_abertos AS
SELECT em.id_emprestimo,
       le.nome   AS leitor,
       le.email,
       l.titulo,
       ex.codigo_barras,
       em.data_emprestimo,
       em.data_prevista,
       CASE
           WHEN em.data_prevista < CURRENT_DATE THEN 'atrasado'
           WHEN em.data_prevista = CURRENT_DATE THEN 'vence hoje'
           ELSE 'no prazo'
       END AS status
FROM emprestimo em
JOIN leitor le   ON le.id_leitor = em.id_leitor
JOIN exemplar ex ON ex.id_exemplar = em.id_exemplar
JOIN livro l     ON l.id_livro = ex.id_livro
WHERE em.data_devolucao IS NULL;


-- exemplos de uso:
-- SELECT * FROM vw_acervo WHERE disponiveis = 0;
-- SELECT leitor, email, titulo FROM vw_emprestimos_abertos WHERE status = 'atrasado';
