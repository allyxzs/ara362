<p align="center">
  <img src="assets/logo.svg" alt="ARA 362 — Gazeta dos Primos" width="240">
</p>

<h1 align="center">ARA 362 — Teoria analítica dos números em Raku</h1>

<p align="center"><em>"Os primos, em média."</em></p>

<p align="center">
  <img src="assets/demo.gif" alt="Demonstração do ARA 362 em ação" width="820">
</p>

<p align="center">
  <img src="assets/print.png" alt="Saída do demo do ARA 362" width="820">
</p>

O **ARA 362** é um agente matemático especializado em **teoria analítica dos
números**, escrito em **Raku** (Rakudo), sem nenhum módulo externo. Ele conta
primos com um crivo de Eratóstenes até 10⁷ e confronta a contagem com as
previsões clássicas — x/ln x e a integral logarítmica li(x) —, calcula as
funções de Chebyshev θ(x) e ψ(x), a função de Mertens M(x), somas de
Dirichlet, ζ(s) e η(s), primos gêmeos, partições de Goldbach e o postulado
de Bertrand. A interface web é uma **gazeta antiga**: papel jornal amarelado,
manchete serifada, colunas com filetes, tabela de cotações dos primos e um
carimbo vermelho de redação.

<p align="center">
  <img src="assets/grafico.svg" alt="Gráfico de pi(x), li(x) e x/ln x até um milhão" width="760">
</p>

## Resultados conferidos

| x | π(x) | x/ln x | li(x) | π(x) − li(x) |
|---:|---:|---:|---:|---:|
| 100 | 25 | 21,7 | 30,1 | −5,1 |
| 1.000 | 168 | 144,8 | 177,6 | −9,6 |
| 10.000 | 1.229 | 1.085,7 | 1.246,1 | −17,1 |
| 100.000 | 9.592 | 8.685,9 | 9.629,8 | −37,8 |
| 1.000.000 | 78.498 | 72.382,4 | 78.627,5 | −129,5 |
| 10.000.000 | 664.579 | 620.420,7 | — | — |

- **Chebyshev:** ψ(10⁶) = 999.586,6, ou seja ψ(x)/x ≈ 0,99959 em x = 10⁶.
- **Mertens:** M(100) = 1, M(10.000) = −23, M(1.000.000) = 212;
  Σ_{n≤10⁶} μ(n)/n ≈ 0,000201.
- **Somas de Dirichlet:** H₁₀₀₀₀₀ ≈ 12,090146130 (γ estimado 0,577215665);
  Σ_{n≤100000} τ(n) = 1.166.750; Σ_{n≤100000} φ(n) = 3.039.650.754.
- **Zeta e eta:** ζ(2) = π²/6, ζ(3) ≈ 1,202056903160 (Apéry),
  η(1) = ln 2, ζ(1/2) ≈ −1,4603545088 por continuação via η.
- **Gêmeos:** 8.169 pares até 10⁶; constante de Brun parcial ≈ 1,710776931.
- **Goldbach:** verificado até 10.000; 100.000 tem 810 partições.
- **Bertrand:** verificado até 100.000. Maior lacuna até 10⁶: 114,
  depois do primo 492.113.

## Como rodar

Pré-requisito: Rakudo (Raku).

```sh
sudo apt-get install -y rakudo
```

```sh
./bin/ara362 --version     # ARA 362 1.0.0
./bin/ara362 demo          # demonstração determinística
./bin/ara362 pi 1000000
./bin/ara362 chebyshev 100000
./bin/ara362 mertens 100000
./bin/ara362 somas 100000
./bin/ara362 zeta 3
./bin/ara362 zeta 0.5
./bin/ara362 gemeos 1000000
./bin/ara362 goldbach 100
./bin/ara362 serve         # http://127.0.0.1:3620/
./bin/ara362 test          # 103 verificações
```

Saída real de `./bin/ara362 pi 1000000`:

```text
pi(1000000) = 78498
x/ln x = 72382.413651
li(x) = 78627.549159
pi(x) - li(x) = -129.549159
```

E de `./bin/ara362 zeta 3`:

```text
zeta(3) = 1.202056903160
eta(3) = 0.901542677370
```

O lançador procura o `raku` em `$RAKU`, em `~/rakudo` (instalação extraída
de `.deb`s, usada no desenvolvimento) ou no `PATH`.

## Interface web e API

`./bin/ara362 serve [--port 3620]` sobe a gazeta **somente em 127.0.0.1**,
com servidor HTTP mínimo em Raku (`IO::Socket::INET`, do core). A página traz
manchete, colunas, tabela de cotações e um formulário que consulta a API:

| Rota | Resposta |
|---|---|
| `GET /` | a gazeta (HTML) |
| `GET /api/pi?x=1000000` | π(x), x/ln x, li(x), π(x) − li(x) |
| `GET /api/chebyshev?x=1000` | θ(x), ψ(x), ψ(x)/x |
| `GET /api/mertens?x=10000` | M(x), Σ μ(n)/n |
| `GET /api/zeta?s=2` | ζ(s), η(s) (s ≠ 1; continuação para s ≤ 1) |
| `GET /api/gemeos?x=100000` | pares gêmeos, Brun parcial |
| `GET /api/goldbach?n=100` | partições de Goldbach de n |
| `GET /api/grafico.svg` | o gráfico da edição |

Parâmetro inválido responde 400, rota desconhecida 404 e método diferente
de GET, 405.

## Como funciona

- **Crivo de Eratóstenes só de ímpares** em `Buf[uint8]`, com loops de
  inteiros nativos; π(x) por busca binária na lista de primos.
- **li(x)** por quadratura de Simpson na variável u = ln t
  (integrando eᵘ/u), somada a li(2).
- **μ e φ** por crivos multiplicativos preguiçosos em arrays nativos;
  **Στ(n)** agrupando quocientes ⌊x/d⌋ iguais, em O(√x).
- **ζ(s)** para s > 1 por soma direta + Euler–Maclaurin (Bernoulli B₂…B₈);
  **η(s)** pela transformada de Euler da série alternada, o que também dá
  a continuação ζ(s) = η(s)/(1 − 2¹⁻ˢ) para s ≤ 1, s ≠ 1.
- Os arquivos de `src/` são carregados com `EVALFILE` (cada um devolve a
  sua classe), sem depender de pré-compilação de módulos.

## Estrutura

```text
bin/ara362            lançador (acha o raku)
src/nucleo.raku       crivo, pi/li, Chebyshev, Mertens, somas, zeta/eta
src/demo.raku         demonstração determinística
src/svg.raku          gera assets/grafico.svg
src/pagina.raku       a gazeta (HTML)
src/web.raku          servidor HTTP só em 127.0.0.1 + API JSON
src/main.raku         CLI
tests/testes.raku     103 verificações com âncoras independentes
tools/make_gifs.py    gera demo.gif e print.png da saída real (PIL)
assets/               logo.svg, grafico.svg, demo.gif, print.png
```

## Testes

```sh
make test
```

103 verificações: π(10ᵏ) até 10⁷, li(x) e o erro do TNP, θ/ψ, μ/Mertens
(inclusive Σ_{d|n} μ(d) = 0), somas de Dirichlet (inclusive
Σ_{d|n} φ(d) = n), ζ/η contra valores fechados, gêmeos/Brun, Goldbach,
Bertrand, maior lacuna e o `grafico.svg` byte a byte contra o gerador.
As âncoras foram conferidas independentemente do código Raku.

## Ressalvas honestas

- O crivo vai até 10⁷ no comando `pi` (e 10⁶ nos demais e na API);
  π(10⁷) leva alguns segundos em Raku.
- li(x) é quadratura numérica (erro ≪ 10⁻³ na faixa calculada), não uma
  expansão assintótica; π(x) < li(x) em toda a tabela, sem alegação sobre
  o número de Skewes.
- ζ(s) por Euler–Maclaurin vale para s > 1; para s ≤ 1 usamos a
  continuação via η(s), válida para s ≠ 1 (testada em s = 0 e s = 1/2).
- A constante de Brun reportada é a soma parcial até x, não o limite.
- Goldbach e Bertrand são verificações finitas nos limites indicados,
  não demonstrações.

## Licença

MIT. Veja [LICENSE](LICENSE).
