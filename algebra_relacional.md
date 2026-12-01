# Consultas em álgebra relacional

As consultas marcadas com **(AR)** no `03_consultas.sql`, escritas em álgebra relacional.
Para ficar mais curto, uso a primeira letra das tabelas: **L** = livro, **E** = editora, **Em** = emprestimo, **Ex** = exemplar, **Le** = leitor, **LA** = livro_autor, **A** = autor.

Símbolos: σ seleção · π projeção · ⋈ junção natural/theta · γ agrupamento · − diferença · ÷ divisão · ρ renomear

---

### 1. Título e editora dos livros de Computação

```
π titulo, nome ( σ categoria = 'Computação' (L) ⋈ L.id_editora = E.id_editora E )
```

Primeiro filtra (σ) só os livros de Computação, junta (⋈) com editora e projeta (π) as duas colunas. Fazer a seleção antes da junção deixa a junção menor.

---

### 5. Empréstimos em aberto

```
π Le.nome, titulo, data_emprestimo, data_prevista (
    σ data_devolucao IS NULL (Em) ⋈ Le ⋈ Ex ⋈ L
)
```

---

### 7. Livros que nunca foram emprestados

Todos os livros **menos** os que aparecem em algum empréstimo:

```
LivrosEmprestados ← π id_livro (Em ⋈ Ex)

Resultado ← π titulo ( (π id_livro (L) − LivrosEmprestados) ⋈ L )
```

No SQL fiz de dois jeitos (LEFT JOIN e NOT EXISTS), mas a ideia é essa diferença de conjuntos.

---

### 9. Leitores com 3 empréstimos ou mais

```
Contagem ← γ id_leitor ; COUNT(id_emprestimo) → qtd (Em)

Resultado ← π nome, qtd ( σ qtd ≥ 3 (Contagem) ⋈ Le )
```

O γ é o GROUP BY e o σ depois dele faz o papel do HAVING.

---

### 14. Divisão: leitores que pegaram todos os livros do Machado de Assis

Essa é a consulta clássica de divisão.

```
LivrosMachado ← π id_livro ( σ nome = 'Machado de Assis' (A) ⋈ LA )

LeitorLivro   ← π id_leitor, id_livro (Em ⋈ Ex)

Resultado     ← π nome ( (LeitorLivro ÷ LivrosMachado) ⋈ Le )
```

`LeitorLivro ÷ LivrosMachado` devolve os `id_leitor` que aparecem combinados com **todos** os `id_livro` de LivrosMachado.

Como SQL não tem operador de divisão, no `03_consultas.sql` ela virou dois `NOT EXISTS`:
"não existe livro do Machado que esse leitor não tenha pego".

---

### 15. Leitores que nunca devolveram com atraso

```
Atrasados ← π nome ( σ data_devolucao > data_prevista (Em) ⋈ Le )

Resultado ← π nome (Le) − Atrasados
```

No SQL isso é o `EXCEPT`.
