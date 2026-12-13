# main.raku - ponto de entrada e CLI do ARA 362.
# Os arquivos irmaos sao carregados com EVALFILE (cada um devolve
# a sua classe); assim nao dependemos de pre-compilacao de modulos.

my $dir = $?FILE.IO.parent.Str;
my $A = EVALFILE("$dir/nucleo.raku");
my $Demo = EVALFILE("$dir/demo.raku");
my $Svg = EVALFILE("$dir/svg.raku");
my $Pagina = EVALFILE("$dir/pagina.raku");
my $Web = EVALFILE("$dir/web.raku");

sub ajuda() {
    say 'ARA 362 — Teoria analítica dos números em Raku';
    say 'Uso: ./bin/ara362 <comando> [argumentos]';
    say 'Comandos:';
    say '  --version      mostra a versão';
    say '  demo           demonstração determinística';
    say '  pi [x]         pi(x), x/ln x e li(x) (x até 10000000)';
    say '  chebyshev [x]  theta(x) e psi(x)';
    say '  mertens [x]    M(x) e soma de mu(n)/n';
    say '  somas [x]      H_x, soma tau(n), soma phi(n)';
    say '  zeta [s]       zeta(s) e eta(s) (s != 1)';
    say '  gemeos [x]     pares gêmeos e constante de Brun parcial';
    say '  goldbach [n]   partições de Goldbach de n par';
    say '  serve [--port 3620]  interface web em 127.0.0.1';
    1;
}

sub inteiro(Str $texto, Int $padrao, Int $min, Int $max) {
    return $padrao without $texto;
    return Nil unless $texto ~~ /^ '-'? \d+ $/;
    my $v = $texto.Int;
    ($min <= $v <= $max) ?? $v !! Nil;
}

sub principal(@args) {
    exit ajuda() unless @args.elems;
    my $comando = @args[0];
    my $arg = @args[1];
    given $comando {
        when '--version' { say 'ARA 362 1.0.0' }
        when 'demo' { print $Demo.new.texto($A) }
        when 'grafico' { print $Svg.new.grafico($A) }
        when 'pagina' { print $Pagina.new.html }
        when 'pi' {
            my $x = inteiro($arg, 1000000, 2, 10000000);
            exit ajuda() without $x;
            my $a = $A.new(limite => $x);
            say sprintf('pi(%d) = %d', $x, $a.pi($x));
            say sprintf('x/ln x = %.6f', $a.x-sobre-ln-x($x.Num));
            say sprintf('li(x) = %.6f', $a.li($x.Num));
            say sprintf('pi(x) - li(x) = %.6f', $a.pi($x) - $a.li($x.Num));
        }
        when 'chebyshev' {
            my $x = inteiro($arg, 100000, 2, 1000000);
            exit ajuda() without $x;
            my $a = $A.new(limite => $x);
            say sprintf('theta(%d) = %.6f', $x, $a.theta($x));
            say sprintf('psi(%d) = %.6f (psi(x)/x = %.6f)',
                $x, $a.psi($x), $a.psi($x) / $x);
        }
        when 'mertens' {
            my $x = inteiro($arg, 100000, 1, 1000000);
            exit ajuda() without $x;
            my $a = $A.new(limite => $x);
            say 'M(' ~ $x ~ ') = ' ~ $a.mertens($x);
            say sprintf('soma mu(n)/n = %.6f', $a.soma-mu-sobre-n($x));
        }
        when 'somas' {
            my $x = inteiro($arg, 100000, 1, 1000000);
            exit ajuda() without $x;
            my $a = $A.new(limite => $x);
            say sprintf('H_%d = %.9f (gama estimado %.9f)',
                $x, $a.harmonico($x), $a.gama-estimado($x));
            say 'soma tau(n) = ' ~ $a.soma-tau($x)
                ~ sprintf(' (assintotica %.1f)',
                    $x * $x.log + (2 * 0.5772156649015329 - 1) * $x);
            say 'soma phi(n) = ' ~ $a.soma-phi($x)
                ~ sprintf(' (assintotica %.1f)', 3 * $x ** 2 / pi ** 2);
        }
        when 'zeta' {
            my $bruto = $arg // '2';
            exit ajuda() unless $bruto ~~ /^ '-'? \d+ ('.' \d+)? $/;
            my $s = $bruto.Num;
            exit ajuda() if $s == 1 || $s < -2 || $s > 10;
            my $a = $A.new(limite => 100);
            my $zeta = $s > 1 ?? $a.zeta($s) !! $a.zeta-continuada($s);
            say sprintf('zeta(%s) = %.12f', $bruto, $zeta);
            say sprintf('eta(%s) = %.12f', $bruto, $a.eta($s));
        }
        when 'gemeos' {
            my $x = inteiro($arg, 1000000, 3, 1000000);
            exit ajuda() without $x;
            my $a = $A.new(limite => $x);
            say 'pares gêmeos até ' ~ $x ~ ': ' ~ $a.gemeos($x);
            say sprintf('Brun parcial = %.9f', $a.brun-parcial($x));
        }
        when 'goldbach' {
            my $n = inteiro($arg, 100, 4, 1000000);
            exit ajuda() if !$n.defined || $n % 2 == 1;
            my $a = $A.new(limite => $n);
            say 'partições de Goldbach de ' ~ $n ~ ': ' ~ $a.goldbach($n);
        }
        when 'serve' {
            my $porta = 3620;
            if @args.elems >= 3 && @args[1] eq '--port' {
                $porta = inteiro(@args[2], 3620, 1, 65535) // exit ajuda();
            }
            elsif @args.elems > 1 { exit ajuda() }
            $Web.new.servir($A, $Svg, $Pagina, $porta);
        }
        default { exit ajuda() }
    }
}

principal(@*ARGS);
