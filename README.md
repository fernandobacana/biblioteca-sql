# Banco de Dados de Biblioteca

Banco de dados em **PostgreSQL** para uma biblioteca universitária: acervo, exemplares, leitores e empréstimos.
Fiz pra praticar o que vi na matéria de Banco de Dados: modelagem, SQL e álgebra relacional.

## Modelo

```mermaid
erDiagram
    EDITORA ||--o{ LIVRO : publica
    LIVRO ||--o{ LIVRO_AUTOR : tem
    AUTOR ||--o{ LIVRO_AUTOR : escreve
    LIVRO ||--|{ EXEMPLAR : "possui cópias"
    EXEMPLAR ||--o{ EMPRESTIMO : "é emprestado em"
    LEITOR ||--o{ EMPRESTIMO : faz

    LIVRO {
        int id_livro PK
        varchar titulo
        int ano_publicacao
        varchar categoria
        int id_editora FK
    }
    EXEMPLAR {
        int id_exemplar PK
        int id_livro FK
        varchar codigo_barras
        varchar situacao
    }
    EMPRESTIMO {
        int id_emprestimo PK
        int id_exemplar FK
        int id_leitor FK
        date data_emprestimo
        date data_prevista
        date data_devolucao
    }
    LEITOR {
        int id_leitor PK
        varchar nome
        varchar email
        varchar curso
    }
```

Algumas decisões:
- **Livro ≠ exemplar**: o livro é a obra, o exemplar é a cópia física. A biblioteca pode ter 3 cópias do mesmo livro, e o empréstimo é de uma cópia específica.
- **livro_autor** resolve o N:N (o livro de algoritmos, por exemplo, tem 4 autores).
- `data_devolucao` nula quer dizer que o livro ainda não voltou.
- `CHECK`s impedem dados errados, tipo devolver antes de pegar ou uma situação que não existe.

## Arquivos

| Arquivo | O que tem |
|---------|-----------|
| `01_criar_tabelas.sql` | Criação das tabelas, chaves e restrições |
| `02_inserir_dados.sql` | Dados de exemplo (livros reais, leitores e empréstimos inventados) |
| `03_consultas.sql` | 15 consultas: JOIN, GROUP BY/HAVING, subconsultas, NOT EXISTS, EXCEPT, divisão |
| `04_views.sql` | Views do acervo e dos empréstimos em aberto |
| `05_testes.sql` | Testes que conferem se as restrições funcionam |
| `algebra_relacional.md` | Algumas das consultas escritas em álgebra relacional |

## Como rodar

Com o PostgreSQL instalado:

```bash
createdb biblioteca
psql -d biblioteca -f 01_criar_tabelas.sql
psql -d biblioteca -f 02_inserir_dados.sql
psql -d biblioteca -f 04_views.sql
psql -d biblioteca -f 05_testes.sql
psql -d biblioteca -f 03_consultas.sql
```

No pgAdmin dá pra abrir cada arquivo no Query Tool e executar na mesma ordem.
Os testes mostram `ok: ...` para cada regra que passou.

## Exemplos de resultado

Livros que nunca foram emprestados (consulta 7):

```
            titulo
------------------------------
 Algoritmos: Teoria e Prática
 Grande Sertão: Veredas
 O Cortiço
```

Multa dos devolvidos com atraso, R$ 1,50 por dia (consulta 12):

```
     nome     |               titulo                | dias_atraso | multa
--------------+-------------------------------------+-------------+-------
 Carla Mendes | Python para Análise de Dados        |           9 | 13.50
 Felipe Alves | Introdução à Programação com Python |           6 |  9.00
 Ana Souza    | Memórias Póstumas de Brás Cubas     |           3 |  4.50
```
