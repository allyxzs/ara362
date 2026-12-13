# web.raku - servidor HTTP minimo em Raku (IO::Socket::INET do core),
# somente 127.0.0.1. Pagina, grafico e API vem do nucleo.

class Web362 {
    method servir($A, $Svg, $Pagina, Int $porta) {
        my $a = $A.new(limite => 1_000_000);
        my $grafico = $Svg.new.grafico($A);
        my $pagina = $Pagina.new.html;
        my $ouvinte = IO::Socket::INET.new(
            :listen, :localhost<127.0.0.1>, :localport($porta));
        say "ARA 362 ouvindo em http://127.0.0.1:$porta/ (Ctrl+C para parar)";
        loop {
            my $conn = $ouvinte.accept;
            my $pedido = $conn.recv;
            my ($metodo, $alvo) = ($pedido // '').split(' ')[0, 1];
            my ($codigo, $tipo, $corpo) = self.responder(
                $a, $grafico, $pagina, $metodo // '', $alvo // '');
            my %razao = 200 => 'OK', 400 => 'Bad Request',
                        404 => 'Not Found', 405 => 'Method Not Allowed';
            my $resposta = "HTTP/1.1 $codigo {%razao{$codigo}}\r\n"
                ~ "Content-Type: $tipo\r\n"
                ~ "Content-Length: {$corpo.encode.bytes}\r\n"
                ~ "Connection: close\r\n\r\n" ~ $corpo;
            $conn.print($resposta);
            $conn.close;
        }
    }

    method erro(Int $codigo, Str $mensagem) {
        ($codigo, 'application/json; charset=utf-8',
         '{"erro":"' ~ $mensagem ~ '"}' ~ "\n");
    }

    method inteiro(%q, Str $nome, Int $padrao, Int $min, Int $max) {
        my $bruto = %q{$nome};
        return $padrao without $bruto;
        return Nil unless $bruto ~~ /^ '-'? \d+ $/;
        my $v = $bruto.Int;
        ($min <= $v <= $max) ?? $v !! Nil;
    }

    method responder($a, $grafico, $pagina, Str $metodo, Str $alvo) {
        return self.erro(405, 'método não permitido') if $metodo ne 'GET';
        my ($caminho, $query) = $alvo.split('?', 2);
        my %q;
        for ($query // '').split('&') -> $par {
            my ($k, $v) = $par.split('=', 2);
            %q{$k} = $v // '' if $k;
        }
        given $caminho {
            when '/' {
                return (200, 'text/html; charset=utf-8', $pagina);
            }
            when '/api/grafico.svg' {
                return (200, 'image/svg+xml; charset=utf-8', $grafico);
            }
            when '/api/pi' {
                my $x = self.inteiro(%q, 'x', 1000000, 2, 1000000);
                return self.erro(400, 'use ?x= entre 2 e 1000000') without $x;
                return (200, 'application/json; charset=utf-8',
                    sprintf('{"x":%d,"pi":%d,"x_sobre_ln_x":%.6f,"li":%.6f,"pi_menos_li":%.6f}' ~ "\n",
                        $x, $a.pi($x), $a.x-sobre-ln-x($x.Num), $a.li($x.Num),
                        $a.pi($x) - $a.li($x.Num)));
            }
            when '/api/chebyshev' {
                my $x = self.inteiro(%q, 'x', 1000, 2, 1000000);
                return self.erro(400, 'use ?x= entre 2 e 1000000') without $x;
                return (200, 'application/json; charset=utf-8',
                    sprintf('{"x":%d,"theta":%.6f,"psi":%.6f,"psi_sobre_x":%.6f}' ~ "\n",
                        $x, $a.theta($x), $a.psi($x), $a.psi($x) / $x));
            }
            when '/api/mertens' {
                my $x = self.inteiro(%q, 'x', 10000, 1, 1000000);
                return self.erro(400, 'use ?x= entre 1 e 1000000') without $x;
                return (200, 'application/json; charset=utf-8',
                    sprintf('{"x":%d,"mertens":%d,"soma_mu_sobre_n":%.6f}' ~ "\n",
                        $x, $a.mertens($x), $a.soma-mu-sobre-n($x)));
            }
            when '/api/zeta' {
                my $bruto = %q<s> // '2';
                return self.erro(400, 'use ?s= numero diferente de 1')
                    unless $bruto ~~ /^ '-'? \d+ ('.' \d+)? $/;
                my $s = $bruto.Num;
                return self.erro(400, 'zeta tem polo em s=1') if $s == 1;
                return self.erro(400, 'use s entre -2 e 10, s != 1')
                    if $s < -2 || $s > 10;
                my $zeta = $s > 1 ?? $a.zeta($s) !! $a.zeta-continuada($s);
                return (200, 'application/json; charset=utf-8',
                    sprintf('{"s":%s,"zeta":%.12f,"eta":%.12f}' ~ "\n",
                        $bruto, $zeta, $a.eta($s)));
            }
            when '/api/gemeos' {
                my $x = self.inteiro(%q, 'x', 100000, 3, 1000000);
                return self.erro(400, 'use ?x= entre 3 e 1000000') without $x;
                return (200, 'application/json; charset=utf-8',
                    sprintf('{"x":%d,"pares_gemeos":%d,"brun_parcial":%.9f}' ~ "\n",
                        $x, $a.gemeos($x), $a.brun-parcial($x)));
            }
            when '/api/goldbach' {
                my $n = self.inteiro(%q, 'n', 100, 4, 1000000);
                return self.erro(400, 'use ?n= par entre 4 e 1000000')
                    if !$n.defined || $n % 2 == 1;
                return (200, 'application/json; charset=utf-8',
                    sprintf('{"n":%d,"particoes":%d}' ~ "\n", $n, $a.goldbach($n)));
            }
            default {
                return self.erro(404, 'rota não encontrada: ' ~ $caminho);
            }
        }
    }
}

Web362;
