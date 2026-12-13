# testes.raku - harness proprio do ARA 362 (sem framework externo).
# Rode com `make test`. Sai com 0 se tudo passar, 1 se algo falhar.
# Ancoras conferidas independentemente (crivo/somas em Python).

my $raiz = $?FILE.IO.parent.parent.Str;
my $A = EVALFILE("$raiz/src/nucleo.raku");
my $Demo = EVALFILE("$raiz/src/demo.raku");
my $Svg = EVALFILE("$raiz/src/svg.raku");
my $Pagina = EVALFILE("$raiz/src/pagina.raku");

my ($total, $falhas) = 0, 0;
sub verifica(Str $descricao, Bool $condicao) {
    $total++;
    unless $condicao { $falhas++; say "FALHOU: $descricao" }
}
sub igual(Str $descricao, $obtido, $esperado) {
    verifica("$descricao (obtido=$obtido, esperado=$esperado)",
             $obtido eqv $esperado);
}
sub perto(Str $descricao, Num $obtido, Num $esperado, Num $tol) {
    verifica("$descricao (obtido=$obtido, esperado=$esperado, tol=$tol)",
             ($obtido - $esperado).abs <= $tol);
}

my $a = $A.new(limite => 1_000_000);

# ----- crivo e pi(x) -----
igual('pi(10)', $a.pi(10), 4);
igual('pi(100)', $a.pi(100), 25);
igual('pi(1000)', $a.pi(1000), 168);
igual('pi(10000)', $a.pi(10000), 1229);
igual('pi(100000)', $a.pi(100000), 9592);
igual('pi(1000000)', $a.pi(1000000), 78498);
igual('pi(1)', $a.pi(1), 0);
igual('pi(2)', $a.pi(2), 1);
verifica('999983 e primo', $a.eh-primo(999983));
verifica('999984 nao e primo', !$a.eh-primo(999984));
verifica('1 nao e primo', !$a.eh-primo(1));
verifica('2 e primo', $a.eh-primo(2));
verifica('9 nao e primo', !$a.eh-primo(9));

# pi(10^7) com crivo proprio (o numero classico)
my $grande = $A.new(limite => 10_000_000);
igual('pi(10000000)', $grande.pi(10000000), 664579);

# ----- li(x) e x/ln x -----
perto('li(100)', $a.li(100e0), 30.126142e0, 1e-4);
perto('li(1000)', $a.li(1000e0), 177.609658e0, 1e-4);
perto('li(10000)', $a.li(10000e0), 1246.137216e0, 1e-3);
perto('li(100000)', $a.li(100000e0), 9629.809001e0, 1e-3);
perto('li(1000000)', $a.li(1000000e0), 78627.549159e0, 1e-2);
perto('x/ln x em 1000', $a.x-sobre-ln-x(1000e0), 144.764827e0, 1e-5);
perto('pi-li em 1000000', $a.pi(1000000) - $a.li(1000000e0), -129.549e0, 1e-2);
verifica('li vence x/ln x em 10^6',
    ($a.li(1000000e0) - $a.pi(1000000)).abs
    < ($a.pi(1000000) - $a.x-sobre-ln-x(1000000e0)).abs);
verifica('pi(x) < li(x) nos pontos da tabela',
    [&&] (100, 1000, 10000, 100000, 1000000).map({ $a.pi($_) < $a.li($_.Num) }));

# ----- Chebyshev -----
perto('theta(10)', $a.theta(10), 5.347108e0, 1e-5);
perto('theta(100)', $a.theta(100), 83.728390e0, 1e-5);
perto('theta(1000)', $a.theta(1000), 956.245265e0, 1e-5);
perto('theta(1000000)', $a.theta(1000000), 998484.175026e0, 1e-3);
perto('psi(10)', $a.psi(10), 7.832014e0, 1e-5);
perto('psi(100)', $a.psi(100), 94.045311e0, 1e-5);
perto('psi(1000)', $a.psi(1000), 996.680912e0, 1e-5);
perto('psi(1000000)', $a.psi(1000000), 999586.597496e0, 1e-3);
verifica('psi >= theta', $a.psi(10000) >= $a.theta(10000));
perto('psi(x)/x em 10^6 perto de 1', $a.psi(1000000) / 1000000, 0.999587e0, 1e-5);

# ----- Mobius e Mertens -----
igual('mu(1)', $a.mu(1), 1);
igual('mu(2)', $a.mu(2), -1);
igual('mu(4)', $a.mu(4), 0);
igual('mu(6)', $a.mu(6), 1);
igual('mu(30)', $a.mu(30), -1);
igual('mu(210)', $a.mu(210), 1);
igual('mu(12)', $a.mu(12), 0);
igual('M(10)', $a.mertens(10), -1);
igual('M(100)', $a.mertens(100), 1);
igual('M(1000)', $a.mertens(1000), 2);
igual('M(10000)', $a.mertens(10000), -23);
igual('M(100000)', $a.mertens(100000), -48);
igual('M(1000000)', $a.mertens(1000000), 212);
perto('soma mu(n)/n ate 10^6 ~ 0', $a.soma-mu-sobre-n(1000000), 0.000201e0, 1e-5);
# identidade: soma_{d|n} mu(d) = 0 para n > 1
verifica('soma mu(d) sobre divisores de 360 = 0',
    (1..360).grep({ 360 %% $_ }).map({ $a.mu($_) }).sum == 0);

# ----- somas de Dirichlet -----
perto('H_100', $a.harmonico(100), 5.187377518e0, 1e-8);
perto('H_1000', $a.harmonico(1000), 7.485470861e0, 1e-8);
perto('H_100000', $a.harmonico(100000), 12.090146130e0, 1e-8);
perto('gama estimado em 100000', $a.gama-estimado(100000),
      0.577215665e0, 1e-8);
igual('soma tau ate 1000', $a.soma-tau(1000), 7069);
igual('soma tau ate 10000', $a.soma-tau(10000), 93668);
igual('soma tau ate 100000', $a.soma-tau(100000), 1166750);
igual('soma tau ate 1000000', $a.soma-tau(1000000), 13970034);
perto('soma tau ~ x ln x + (2gama-1)x',
      $a.soma-tau(100000).Num,
      100000 * 100000.log + (2 * 0.5772156649015329 - 1) * 100000, 100e0);
igual('phi(1)', $a.phi(1), 1);
igual('phi(10)', $a.phi(10), 4);
igual('phi(36)', $a.phi(36), 12);
igual('phi(100)', $a.phi(100), 40);
igual('soma phi ate 1000', $a.soma-phi(1000), 304192);
igual('soma phi ate 10000', $a.soma-phi(10000), 30397486);
igual('soma phi ate 100000', $a.soma-phi(100000), 3039650754);
perto('soma phi ~ 3x^2/pi^2',
      $a.soma-phi(100000).Num / (3 * 100000 ** 2 / pi ** 2), 1e0, 1e-4);
# identidade: soma_{d|n} phi(d) = n
verifica('soma phi(d) sobre divisores de 360 = 360',
    (1..360).grep({ 360 %% $_ }).map({ $a.phi($_) }).sum == 360);

# ----- zeta e eta -----
perto('zeta(2) = pi^2/6', $a.zeta(2e0), pi ** 2 / 6, 1e-11);
perto('zeta(3) Apery', $a.zeta(3e0), 1.202056903160e0, 1e-11);
perto('zeta(4) = pi^4/90', $a.zeta(4e0), pi ** 4 / 90, 1e-11);
perto('zeta(10)', $a.zeta(10e0), 1.000994575128e0, 1e-11);
perto('eta(1) = ln 2', $a.eta(1e0), 2.log, 1e-11);
perto('eta(2) = pi^2/12', $a.eta(2e0), pi ** 2 / 12, 1e-11);
perto('zeta(1/2) continuada', $a.zeta-continuada(0.5e0),
      -1.460354508810e0, 1e-9);
perto('zeta(0) continuada = -1/2', $a.zeta-continuada(0e0), -0.5e0, 1e-11);
perto('eta = zeta (1-2^(1-s)) em s=3',
      $a.eta(3e0), $a.zeta(3e0) * (1 - 2 ** -2), 1e-11);

# ----- gemeos, Goldbach, Bertrand, lacunas -----
igual('gemeos ate 100', $a.gemeos(100), 8);
igual('gemeos ate 1000', $a.gemeos(1000), 35);
igual('gemeos ate 10000', $a.gemeos(10000), 205);
igual('gemeos ate 100000', $a.gemeos(100000), 1224);
igual('gemeos ate 1000000', $a.gemeos(1000000), 8169);
perto('Brun parcial ate 10^6', $a.brun-parcial(1000000),
      1.710776931e0, 1e-8);
verifica('Brun parcial cresce com x',
    $a.brun-parcial(100000) < $a.brun-parcial(1000000));
igual('goldbach(10)', $a.goldbach(10), 2);
igual('goldbach(100)', $a.goldbach(100), 6);
igual('goldbach(1000)', $a.goldbach(1000), 28);
igual('goldbach(10000)', $a.goldbach(10000), 127);
igual('goldbach(100000)', $a.goldbach(100000), 810);
verifica('Goldbach verificado ate 10000', $a.goldbach-verifica(10000));
verifica('Bertrand verificado ate 100000', $a.bertrand-verifica(100000));
my ($lacuna, $onde) = $a.maior-lacuna(1000000);
igual('maior lacuna ate 10^6', $lacuna, 114);
igual('maior lacuna depois de', $onde, 492113);
my ($lacuna2, $onde2) = $a.maior-lacuna(100);
igual('maior lacuna ate 100', $lacuna2, 8);
igual('maior lacuna ate 100 depois de', $onde2, 89);

# ----- grafico, pagina e demo -----
my $grafico = $Svg.new.grafico($A);
verifica('grafico comeca com <svg', $grafico.starts-with('<svg'));
verifica('grafico termina com </svg>',
    $grafico.ends-with("</svg>\n"));
verifica('grafico deterministico', $grafico eq $Svg.new.grafico($A));
verifica('grafico tem carimbo pi(10^6)',
    $grafico.contains('pi(10^6) = 78498'));
my $commitado = '';
try { $commitado = "$raiz/assets/grafico.svg".IO.slurp }
verifica('assets/grafico.svg e byte a byte o gerador',
    $commitado eq $grafico);
my $pagina = $Pagina.new.html;
verifica('pagina tem formulario', $pagina.contains('<form'));
verifica('pagina menciona Gazeta', $pagina.contains('Gazeta dos Primos'));
my $demo = $Demo.new.texto($A);
verifica('demo menciona ARA 362', $demo.contains('ARA 362'));
verifica('demo menciona Mertens', $demo.contains('M(1000000)=212'));
verifica('demo deterministico', $demo eq $Demo.new.texto($A));

say ($total - $falhas) ~ '/' ~ $total ~ ' testes passaram';
if $falhas { say "$falhas falha(s)!"; exit 1 }
exit 0;
