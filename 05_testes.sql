-- =========================================================
-- Testes: confere se as regras do banco estão funcionando
-- Se algum falhar, o script para com uma mensagem "FALHOU"
-- Rodar depois dos arquivos 01 a 04
-- =========================================================

-- os dados foram todos inseridos?
DO $$
BEGIN
    IF (SELECT COUNT(*) FROM livro) <> 13      THEN RAISE EXCEPTION 'FALHOU: esperava 13 livros'; END IF;
    IF (SELECT COUNT(*) FROM exemplar) <> 18   THEN RAISE EXCEPTION 'FALHOU: esperava 18 exemplares'; END IF;
    IF (SELECT COUNT(*) FROM emprestimo) <> 18 THEN RAISE EXCEPTION 'FALHOU: esperava 18 empréstimos'; END IF;
    RAISE NOTICE 'ok: quantidade de registros';
END $$;

-- todo exemplar emprestado tem que ter um empréstimo em aberto (e vice-versa)
DO $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM exemplar ex
        WHERE (ex.situacao = 'emprestado') <> EXISTS (
            SELECT 1 FROM emprestimo em
            WHERE em.id_exemplar = ex.id_exemplar AND em.data_devolucao IS NULL)
    ) THEN
        RAISE EXCEPTION 'FALHOU: situação dos exemplares não bate com os empréstimos';
    END IF;
    RAISE NOTICE 'ok: situação dos exemplares';
END $$;

-- não pode devolver antes de pegar
DO $$
BEGIN
    INSERT INTO emprestimo (id_exemplar, id_leitor, data_emprestimo, data_prevista, data_devolucao)
    VALUES (1, 1, '2026-05-10', '2026-05-24', '2026-05-01');
    RAISE EXCEPTION 'FALHOU: aceitou devolução antes do empréstimo';
EXCEPTION WHEN check_violation THEN
    RAISE NOTICE 'ok: devolução antes do empréstimo bloqueada';
END $$;

-- email de leitor não pode repetir
DO $$
BEGIN
    INSERT INTO leitor (nome, email) VALUES ('Outra Ana', 'ana.souza@exemplo.com');
    RAISE EXCEPTION 'FALHOU: aceitou email repetido';
EXCEPTION WHEN unique_violation THEN
    RAISE NOTICE 'ok: email repetido bloqueado';
END $$;

-- não dá pra emprestar exemplar que não existe
DO $$
BEGIN
    INSERT INTO emprestimo (id_exemplar, id_leitor, data_prevista) VALUES (999, 1, CURRENT_DATE + 14);
    RAISE EXCEPTION 'FALHOU: aceitou exemplar inexistente';
EXCEPTION WHEN foreign_key_violation THEN
    RAISE NOTICE 'ok: chave estrangeira funcionando';
END $$;

-- situação só aceita os 3 valores
DO $$
BEGIN
    UPDATE exemplar SET situacao = 'perdido' WHERE id_exemplar = 1;
    RAISE EXCEPTION 'FALHOU: aceitou situação inválida';
EXCEPTION WHEN check_violation THEN
    RAISE NOTICE 'ok: situação inválida bloqueada';
END $$;

-- a divisão (consulta 14) tem que achar só a Ana
DO $$
DECLARE
    resultado TEXT;
BEGIN
    SELECT STRING_AGG(le.nome, ',') INTO resultado
    FROM leitor le
    WHERE NOT EXISTS (
        SELECT 1 FROM livro_autor la JOIN autor a ON a.id_autor = la.id_autor
        WHERE a.nome = 'Machado de Assis'
          AND NOT EXISTS (
              SELECT 1 FROM emprestimo em JOIN exemplar ex ON ex.id_exemplar = em.id_exemplar
              WHERE em.id_leitor = le.id_leitor AND ex.id_livro = la.id_livro));

    IF resultado IS DISTINCT FROM 'Ana Souza' THEN
        RAISE EXCEPTION 'FALHOU: divisão retornou %', resultado;
    END IF;
    RAISE NOTICE 'ok: divisão relacional';
END $$;
