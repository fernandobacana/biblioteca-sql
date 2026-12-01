-- =========================================================
-- Consultas
-- As de número marcado com (AR) estão também em álgebra relacional
-- no arquivo algebra_relacional.md
-- =========================================================


-- 1 (AR) Título e editora de cada livro de Computação
SELECT l.titulo, e.nome AS editora
FROM livro l
JOIN editora e ON e.id_editora = l.id_editora
WHERE l.categoria = 'Computação'
ORDER BY l.titulo;


-- 2 Livros publicados antes de 1950, do mais antigo pro mais novo
SELECT titulo, ano_publicacao
FROM livro
WHERE ano_publicacao < 1950
ORDER BY ano_publicacao;


-- 3 Autores de cada livro numa linha só (relação N:N)
SELECT l.titulo, STRING_AGG(a.nome, ', ' ORDER BY a.nome) AS autores
FROM livro l
JOIN livro_autor la ON la.id_livro = l.id_livro
JOIN autor a        ON a.id_autor = la.id_autor
GROUP BY l.id_livro, l.titulo
ORDER BY l.titulo;


-- 4 Quantos exemplares cada livro tem e quantos estão disponíveis
SELECT l.titulo,
       COUNT(*) AS total,
       SUM(CASE WHEN ex.situacao = 'disponivel' THEN 1 ELSE 0 END) AS disponiveis
FROM livro l
JOIN exemplar ex ON ex.id_livro = l.id_livro
GROUP BY l.id_livro, l.titulo
ORDER BY l.titulo;


-- 5 (AR) Empréstimos em aberto: quem está com qual livro
SELECT le.nome AS leitor, l.titulo, em.data_emprestimo, em.data_prevista
FROM emprestimo em
JOIN leitor le   ON le.id_leitor = em.id_leitor
JOIN exemplar ex ON ex.id_exemplar = em.id_exemplar
JOIN livro l     ON l.id_livro = ex.id_livro
WHERE em.data_devolucao IS NULL
ORDER BY em.data_prevista;


-- 6 Empréstimos atrasados hoje e quantos dias de atraso
--   (o resultado muda conforme a data em que roda)
SELECT le.nome AS leitor, le.email, l.titulo,
       CURRENT_DATE - em.data_prevista AS dias_atraso
FROM emprestimo em
JOIN leitor le   ON le.id_leitor = em.id_leitor
JOIN exemplar ex ON ex.id_exemplar = em.id_exemplar
JOIN livro l     ON l.id_livro = ex.id_livro
WHERE em.data_devolucao IS NULL
  AND em.data_prevista < CURRENT_DATE
ORDER BY dias_atraso DESC;


-- 7 (AR) Livros que nunca foram emprestados - jeito 1: LEFT JOIN
SELECT l.titulo
FROM livro l
LEFT JOIN exemplar ex   ON ex.id_livro = l.id_livro
LEFT JOIN emprestimo em ON em.id_exemplar = ex.id_exemplar
GROUP BY l.id_livro, l.titulo
HAVING COUNT(em.id_emprestimo) = 0
ORDER BY l.titulo;


-- 8 Mesma coisa - jeito 2: NOT EXISTS
SELECT l.titulo
FROM livro l
WHERE NOT EXISTS (
    SELECT 1
    FROM exemplar ex
    JOIN emprestimo em ON em.id_exemplar = ex.id_exemplar
    WHERE ex.id_livro = l.id_livro
)
ORDER BY l.titulo;


-- 9 (AR) Leitores com 3 empréstimos ou mais
SELECT le.nome, COUNT(*) AS qtd_emprestimos
FROM leitor le
JOIN emprestimo em ON em.id_leitor = le.id_leitor
GROUP BY le.id_leitor, le.nome
HAVING COUNT(*) >= 3
ORDER BY qtd_emprestimos DESC, le.nome;


-- 10 Livro mais emprestado (subconsulta no HAVING pra pegar empates também)
SELECT l.titulo, COUNT(*) AS vezes
FROM emprestimo em
JOIN exemplar ex ON ex.id_exemplar = em.id_exemplar
JOIN livro l     ON l.id_livro = ex.id_livro
GROUP BY l.id_livro, l.titulo
HAVING COUNT(*) = (
    SELECT MAX(qtd) FROM (
        SELECT COUNT(*) AS qtd
        FROM emprestimo em2
        JOIN exemplar ex2 ON ex2.id_exemplar = em2.id_exemplar
        GROUP BY ex2.id_livro
    ) t
);


-- 11 Média de dias que cada leitor fica com o livro (só os devolvidos)
SELECT le.nome,
       ROUND(AVG(em.data_devolucao - em.data_emprestimo), 1) AS media_dias
FROM leitor le
JOIN emprestimo em ON em.id_leitor = le.id_leitor
WHERE em.data_devolucao IS NOT NULL
GROUP BY le.id_leitor, le.nome
ORDER BY media_dias DESC;


-- 12 Multa dos devolvidos com atraso (R$ 1,50 por dia)
SELECT le.nome, l.titulo,
       em.data_devolucao - em.data_prevista AS dias_atraso,
       (em.data_devolucao - em.data_prevista) * 1.50 AS multa
FROM emprestimo em
JOIN leitor le   ON le.id_leitor = em.id_leitor
JOIN exemplar ex ON ex.id_exemplar = em.id_exemplar
JOIN livro l     ON l.id_livro = ex.id_livro
WHERE em.data_devolucao > em.data_prevista
ORDER BY multa DESC;


-- 13 Empréstimos por categoria
SELECT l.categoria, COUNT(*) AS emprestimos
FROM emprestimo em
JOIN exemplar ex ON ex.id_exemplar = em.id_exemplar
JOIN livro l     ON l.id_livro = ex.id_livro
GROUP BY l.categoria;


-- 14 (AR) DIVISÃO: leitores que já pegaram TODOS os livros do Machado de Assis
--    lógica: não existe livro do Machado que esse leitor não tenha pego
SELECT le.nome
FROM leitor le
WHERE NOT EXISTS (
    SELECT 1
    FROM livro_autor la
    JOIN autor a ON a.id_autor = la.id_autor
    WHERE a.nome = 'Machado de Assis'
      AND NOT EXISTS (
          SELECT 1
          FROM emprestimo em
          JOIN exemplar ex ON ex.id_exemplar = em.id_exemplar
          WHERE em.id_leitor = le.id_leitor
            AND ex.id_livro = la.id_livro
      )
);


-- 15 (AR) Leitores que nunca devolveram um livro com atraso (diferença de conjuntos)
SELECT le.nome
FROM leitor le
EXCEPT
SELECT le.nome
FROM leitor le
JOIN emprestimo em ON em.id_leitor = le.id_leitor
WHERE em.data_devolucao > em.data_prevista
ORDER BY nome;
