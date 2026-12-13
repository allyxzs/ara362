# demo.raku - demonstracao deterministica do ARA 362.

class Demo362 {
    method texto($A) {
        my $a = $A.new(limite => 1_000_000);
        my @l;
        @l.push('ARA 362 — Teoria analítica dos números em Raku');
        @l.push('"Os primos, em média."');
        @l.push('');
        @l.push('== O teorema dos números primos ==');
        @l.push(sprintf('  %-9s %-9s %-12s %-12s %s', 'x', 'pi(x)', 'x/ln x', 'li(x)', 'pi(x)-li(x)'));
        for 100, 1000, 10000, 100000, 1000000 -> $x {
            @l.push(sprintf('  %-9d %-9d %-12.1f %-12.1f %.1f',
                $x, $a.pi($x), $a.x-sobre-ln-x($x.Num), $a.li($x.Num),
                $a.pi($x) - $a.li($x.Num)));
        }
        @l.push('  li(x) vence x/ln x em toda a tabela; pi(x) < li(x) aqui');
        @l.push('  (o primeiro cruzamento fica muito além, número de Skewes).');
        @l.push('');
        @l.push('== Chebyshev: psi(x) ~ x ==');
        for 1000, 100000, 1000000 -> $x {
            @l.push(sprintf('  x=%-8d theta(x)=%-12.1f psi(x)=%-12.1f psi(x)/x=%.6f',
                $x, $a.theta($x), $a.psi($x), $a.psi($x) / $x));
        }
        @l.push('');
        @l.push('== Mertens e Möbius ==');
        @l.push('  M(100)=' ~ $a.mertens(100)
            ~ '  M(10000)=' ~ $a.mertens(10000)
            ~ '  M(1000000)=' ~ $a.mertens(1000000));
        @l.push(sprintf('  soma_{n<=1000000} mu(n)/n = %.6f  (tende a 0)',
            $a.soma-mu-sobre-n(1000000)));
        @l.push('');
        @l.push('== Somas de Dirichlet ==');
        @l.push(sprintf('  H_100000 = %.9f;  gama estimado = %.9f',
            $a.harmonico(100000), $a.gama-estimado(100000)));
        @l.push('  soma tau(n), n<=100000: ' ~ $a.soma-tau(100000)
            ~ sprintf('  (x ln x + (2gama-1)x = %.1f)',
                100000 * 100000.log + (2 * 0.5772156649015329 - 1) * 100000));
        @l.push('  soma phi(n), n<=100000: ' ~ $a.soma-phi(100000)
            ~ sprintf('  (3x^2/pi^2 = %.1f)', 3 * 100000 ** 2 / pi ** 2));
        @l.push('');
        @l.push('== Zeta e eta ==');
        @l.push(sprintf('  zeta(2) = %.12f  (pi^2/6 = %.12f)', $a.zeta(2e0), pi ** 2 / 6));
        @l.push(sprintf('  zeta(3) = %.12f  (constante de Apéry)', $a.zeta(3e0)));
        @l.push(sprintf('  eta(1)  = %.12f  (ln 2 = %.12f)', $a.eta(1e0), 2.log));
        @l.push(sprintf('  zeta(1/2) = %.10f  (continuação via eta)',
            $a.zeta-continuada(0.5e0)));
        @l.push('');
        @l.push('== Gêmeos, Goldbach, Bertrand ==');
        @l.push('  pares gêmeos até 10^6: ' ~ $a.gemeos(1000000)
            ~ sprintf(';  Brun parcial = %.9f', $a.brun-parcial(1000000)));
        @l.push('  Goldbach verificado até 10000: '
            ~ ($a.goldbach-verifica(10000) ?? 'sim' !! 'NAO')
            ~ '; partições de 100000: ' ~ $a.goldbach(100000));
        @l.push('  Bertrand verificado até 100000: '
            ~ ($a.bertrand-verifica(100000) ?? 'sim' !! 'NAO'));
        my ($lacuna, $onde) = $a.maior-lacuna(1000000);
        @l.push("  maior lacuna até 10^6: $lacuna (depois do primo $onde)");
        @l.join("\n") ~ "\n";
    }
}

Demo362;
