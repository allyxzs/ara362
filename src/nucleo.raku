# Linguagem principal: Raku.
# nucleo.raku - teoria analitica dos numeros do ARA 362.
# Crivo de Eratostenes (so impares, Buf), somas de Dirichlet,
# Chebyshev, Mertens, zeta/eta e Goldbach. Zero modulos externos.
# Carregado via EVALFILE pelo main/testes (a pre-compilacao de
# modulos do Rakudo extraido chamaria /usr/bin/rakudo fixo).

class Analitica362 {
    has Int $.limite;
    has @.primos;
    has $.comp;          # Buf[uint8]: comp[n div 2] = 1 se n impar composto
    has int @.mu;        # preguicoso, array nativo
    has int @.phi;       # preguicoso, array nativo

    method BUILD(:$!limite = 1_000_000) {
        my int $n = $!limite;
        my int $metade = $n div 2;
        $!comp = Buf[uint8].new(0 xx ($metade + 1));
        my int $lim = $n.sqrt.Int;
        loop (my int $i = 3; $i <= $lim; $i += 2) {
            next if $!comp[$i div 2];
            loop (my int $j = $i * $i; $j <= $n; $j += 2 * $i) {
                $!comp[$j div 2] = 1;
            }
        }
        @!primos = 2;
        loop (my int $p = 3; $p <= $n; $p += 2) {
            @!primos.push($p) unless $!comp[$p div 2];
        }
    }

    method eh-primo(Int $n --> Bool) {
        return False if $n < 2;
        return True if $n == 2;
        return False if $n %% 2;
        die "fora do crivo ($n > $!limite)" if $n > $!limite;
        !$!comp[$n div 2].Bool;
    }

    # pi(x): primos <= x, por busca binaria na lista do crivo.
    method pi(Int $x --> Int) {
        return 0 if $x < 2;
        die "fora do crivo ($x > $!limite)" if $x > $!limite;
        my ($lo, $hi) = 0, @!primos.elems;
        while $lo < $hi {
            my $mid = ($lo + $hi) div 2;
            if @!primos[$mid] <= $x { $lo = $mid + 1 } else { $hi = $mid }
        }
        $lo;
    }

    # li(x) = li(2) + integral_2^x dt/ln t, Simpson na variavel u = ln t
    # (integrando e^u/u, suave). li(2) = 1.0451637801174928.
    method li(Num $x --> Num) {
        return 0e0 if $x <= 2;
        my $a = 2.log;
        my $b = $x.log;
        my $n = 4000;
        my $h = ($b - $a) / $n;
        my $s = 0e0;
        loop (my int $i = 0; $i <= $n; $i++) {
            my $u = $a + $i * $h;
            my $w = $i == 0 || $i == $n ?? 1 !! ($i %% 2 ?? 2 !! 4);
            $s += $w * $u.exp / $u;
        }
        1.0451637801174928e0 + $s * $h / 3;
    }

    method x-sobre-ln-x(Num $x --> Num) { $x / $x.log }

    # Chebyshev theta(x) = soma_{p<=x} ln p; psi(x) = soma_{p^k<=x} ln p.
    method theta(Int $x --> Num) {
        my $s = 0e0;
        for @!primos -> $p { last if $p > $x; $s += $p.log }
        $s;
    }

    method psi(Int $x --> Num) {
        my $s = self.theta($x);
        for @!primos -> $p {
            last if $p * $p > $x;
            my $q = $p * $p;
            while $q <= $x { $s += $p.log; $q *= $p }
        }
        $s;
    }

    # mu de Mobius por crivo: inverte o sinal a cada primo divisor
    # e zera multiplos de quadrados.
    method !monta-mu() {
        return if @!mu.elems;
        @!mu = 1 xx ($!limite + 1);
        @!mu[0] = 0;
        for @!primos -> $p {
            loop (my int $m = $p; $m <= $!limite; $m += $p) { @!mu[$m] = -@!mu[$m] }
            my $q = $p * $p;
            if $q <= $!limite {
                loop (my int $m = $q; $m <= $!limite; $m += $q) { @!mu[$m] = 0 }
            }
        }
    }

    method mu(Int $n --> Int) { self!monta-mu; @!mu[$n] }

    method mertens(Int $x --> Int) {
        self!monta-mu;
        my int $s = 0;
        loop (my int $i = 1; $i <= $x; $i++) { $s += @!mu[$i] }
        $s;
    }

    method soma-mu-sobre-n(Int $x --> Num) {
        self!monta-mu;
        my $s = 0e0;
        loop (my int $i = 1; $i <= $x; $i++) { $s += @!mu[$i] / $i }
        $s;
    }

    # phi de Euler por crivo multiplicativo (preguicoso).
    method !monta-phi() {
        return if @!phi.elems;
        @!phi = 0 .. $!limite;
        for @!primos -> $p {
            loop (my int $m = $p; $m <= $!limite; $m += $p) {
                @!phi[$m] -= @!phi[$m] div $p;
            }
        }
    }

    method phi(Int $n --> Int) { self!monta-phi; @!phi[$n] }

    method soma-phi(Int $x --> Int) {
        self!monta-phi;
        my $s = 0;
        loop (my int $i = 1; $i <= $x; $i++) { $s += @!phi[$i] }
        $s;
    }

    # Problema do divisor: soma_{n<=x} tau(n) = soma_{d<=x} floor(x/d),
    # avaliado em O(sqrt x) agrupando quocientes iguais.
    method soma-tau(Int $x --> Int) {
        my $s = 0;
        my $d = 1;
        while $d <= $x {
            my $q = $x div $d;
            my $dmax = $x div $q;
            $s += $q * ($dmax - $d + 1);
            $d = $dmax + 1;
        }
        $s;
    }

    method harmonico(Int $x --> Num) {
        my $s = 0e0;
        loop (my int $i = 1; $i <= $x; $i++) { $s += 1e0 / $i }
        $s;
    }

    # gamma estimado: H_x - ln x - 1/(2x).
    method gama-estimado(Int $x --> Num) {
        self.harmonico($x) - $x.log - 1e0 / (2 * $x);
    }

    # zeta(s), s > 1: soma ate N + Euler-Maclaurin (Bernoulli B2..B8).
    method zeta(Num $s --> Num) {
        die "zeta aqui so para s > 1 (use eta para continuar)" if $s <= 1;
        my $N = 2000;
        my $soma = 0e0;
        loop (my int $i = 1; $i <= $N; $i++) { $soma += $i ** (-$s) }
        my $n = $N.Num;
        $soma += $n ** (1 - $s) / ($s - 1)
               - 0.5e0 * $n ** (-$s)
               + $s / 12 * $n ** (-$s - 1)
               - $s * ($s + 1) * ($s + 2) / 720 * $n ** (-$s - 3)
               + $s * ($s + 1) * ($s + 2) * ($s + 3) * ($s + 4) / 30240
                 * $n ** (-$s - 5);
        $soma;
    }

    # eta(s) = soma (-1)^(n+1)/n^s por transformada de Euler:
    # eta(s) = soma_n 2^-(n+1) soma_k (-1)^k C(n,k)/(k+1)^s.
    # Vale tambem para 0 < s <= 1 (continuacao via zeta = eta/(1-2^(1-s))).
    method eta(Num $s --> Num) {
        my $total = 0e0;
        my $termos = 70;
        loop (my int $n = 0; $n < $termos; $n++) {
            my $inner = 0e0;
            my $comb = 1;   # C(n,0); recorrencia exata em Int
            loop (my int $k = 0; $k <= $n; $k++) {
                $inner += (($k % 2) ?? -1 !! 1) * $comb.Num / (($k + 1) ** $s);
                if $k < $n { $comb = $comb * ($n - $k) div ($k + 1) }
            }
            $total += $inner / (2e0 ** ($n + 1));
        }
        $total;
    }

    method zeta-continuada(Num $s --> Num) {
        self.eta($s) / (1 - 2 ** (1 - $s));
    }

    # Primos gemeos (p, p+2) com p+2 <= x; constante de Brun parcial.
    method gemeos(Int $x --> Int) {
        my int $c = 0;
        for @!primos -> $p {
            last if $p + 2 > $x;
            $c++ if self.eh-primo($p + 2);
        }
        $c;
    }

    method brun-parcial(Int $x --> Num) {
        my $s = 0e0;
        for @!primos -> $p {
            last if $p + 2 > $x;
            $s += 1e0 / $p + 1e0 / ($p + 2) if self.eh-primo($p + 2);
        }
        $s;
    }

    # Particoes de Goldbach de n par: p <= n/2 primo, n-p primo.
    method goldbach(Int $n --> Int) {
        my int $c = 0;
        for @!primos -> $p {
            last if $p > $n div 2;
            my $q = $n - $p;
            $c++ if $q == 2 || ($q % 2 == 1 && !$!comp[$q div 2]);
        }
        $c;
    }

    method goldbach-verifica(Int $nmax --> Bool) {
        loop (my int $n = 4; $n <= $nmax; $n += 2) {
            return False if self.goldbach($n) == 0;
        }
        True;
    }

    # Bertrand: para cada 2 <= n <= nmax existe primo em (n, 2n).
    method bertrand-verifica(Int $nmax --> Bool) {
        # ponteiro: @!primos[$idx] e o primeiro primo > n
        my $idx = 1;
        loop (my int $n = 2; $n <= $nmax; $n++) {
            $idx++ while @!primos[$idx] <= $n;
            return False if @!primos[$idx] >= 2 * $n;
        }
        True;
    }

    # Maior lacuna entre primos consecutivos ate x: (lacuna, primo inicial).
    method maior-lacuna(Int $x) {
        my ($melhor, $onde) = 0, 0;
        my $ant = 2;
        for @!primos -> $p {
            last if $p > $x;
            if $p - $ant > $melhor { $melhor = $p - $ant; $onde = $ant }
            $ant = $p;
        }
        ($melhor, $onde);
    }
}

Analitica362;
