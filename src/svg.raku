# svg.raku - grafico.svg gerado pelo codigo Raku.
# Identidade: gazeta antiga - papel jornal, filetes, tinta preta,
# um vermelho de carimbo de redacao. Sem efeitos.

class Svg362 {
    method fmt(Num $x --> Str) { sprintf('%.1f', $x) }

    method grafico($A) {
        my $a = $A.new(limite => 1_000_000);
        # pontos em escala log: x = 10^(2 + 4i/40), i=0..40
        my @xs = (0..40).map({ (10 ** (2 + 4 * $_ / 40)).round.Int });
        my $maximo = $a.li(1_000_000e0);
        my ($x0, $y0, $larg, $alt) = 70, 60, 620, 280;
        my &px = -> $x { $x0 + $larg * ($x.log / 10.log - 2) / 4 };
        my &py = -> $v { $y0 + $alt * (1 - $v / $maximo) };
        my @l;
        @l.push('<svg xmlns="http://www.w3.org/2000/svg" width="760" height="440" viewBox="0 0 760 440">');
        @l.push('  <rect width="760" height="440" fill="#f3ead2"/>');
        @l.push('  <rect x="10" y="10" width="740" height="420" fill="none" stroke="#1a1512" stroke-width="2"/>');
        @l.push('  <line x1="24" y1="34" x2="736" y2="34" stroke="#1a1512" stroke-width="3"/>');
        @l.push('  <line x1="24" y1="39" x2="736" y2="39" stroke="#1a1512" stroke-width="1"/>');
        @l.push('  <text x="380" y="30" fill="#1a1512" font-family="Georgia, serif" font-size="15" letter-spacing="3" text-anchor="middle">GAZETA DOS PRIMOS</text>');
        @l.push('  <text x="380" y="58" fill="#1a1512" font-family="Georgia, serif" font-size="24" font-weight="bold" text-anchor="middle">pi(x), li(x) e x/ln x até um milhão</text>');
        # grade horizontal e rotulos
        for 0, 20000, 40000, 60000, 80000 -> $v {
            my $y = self.fmt(py($v.Num));
            @l.push('  <line x1="' ~ $x0 ~ '" y1="' ~ $y ~ '" x2="' ~ ($x0 + $larg)
                ~ '" y2="' ~ $y ~ '" stroke="#c9b98f" stroke-width="1"/>');
            @l.push('  <text x="' ~ ($x0 - 8) ~ '" y="' ~ self.fmt(py($v.Num) + 4)
                ~ '" fill="#1a1512" font-family="Courier New, monospace" font-size="12" text-anchor="end">'
                ~ $v ~ '</text>');
        }
        for 100, 1000, 10000, 100000, 1000000 -> $x {
            @l.push('  <text x="' ~ self.fmt(px($x.Num)) ~ '" y="' ~ ($y0 + $alt + 22)
                ~ '" fill="#1a1512" font-family="Courier New, monospace" font-size="12" text-anchor="middle">'
                ~ $x ~ '</text>');
        }
        @l.push('  <line x1="' ~ $x0 ~ '" y1="' ~ $y0 ~ '" x2="' ~ $x0 ~ '" y2="'
            ~ ($y0 + $alt) ~ '" stroke="#1a1512" stroke-width="2"/>');
        @l.push('  <line x1="' ~ $x0 ~ '" y1="' ~ ($y0 + $alt) ~ '" x2="'
            ~ ($x0 + $larg) ~ '" y2="' ~ ($y0 + $alt)
            ~ '" stroke="#1a1512" stroke-width="2"/>');
        my %series =
            'li' => { cor => '#a33327', larg => 2, dash => ' stroke-dasharray="7 4"',
                      valores => @xs.map({ $a.li($_.Num) }) },
            'xlnx' => { cor => '#5a4a2f', larg => 2, dash => ' stroke-dasharray="2 3"',
                        valores => @xs.map({ $a.x-sobre-ln-x($_.Num) }) },
            'pi' => { cor => '#1a1512', larg => 3, dash => '',
                      valores => @xs.map({ $a.pi($_).Num }) };
        for <li xlnx pi> -> $nome {
            my %s = %series{$nome};
            my @pts;
            for @xs.kv -> $i, $x {
                @pts.push(self.fmt(px($x.Num)) ~ ',' ~ self.fmt(py(%s<valores>[$i])));
            }
            @l.push('  <polyline fill="none" stroke="' ~ %s<cor>
                ~ '" stroke-width="' ~ %s<larg> ~ '"' ~ %s<dash>
                ~ ' points="' ~ @pts.join(' ') ~ '"/>');
        }
        # legenda de redacao
        @l.push('  <rect x="470" y="86" width="218" height="74" fill="#f3ead2" stroke="#1a1512" stroke-width="1"/>');
        @l.push('  <line x1="482" y1="104" x2="522" y2="104" stroke="#1a1512" stroke-width="3"/>');
        @l.push('  <text x="530" y="108" fill="#1a1512" font-family="Georgia, serif" font-size="14">pi(x), contado no crivo</text>');
        @l.push('  <line x1="482" y1="126" x2="522" y2="126" stroke="#a33327" stroke-width="2" stroke-dasharray="7 4"/>');
        @l.push('  <text x="530" y="130" fill="#1a1512" font-family="Georgia, serif" font-size="14">li(x), integral logarítmica</text>');
        @l.push('  <line x1="482" y1="148" x2="522" y2="148" stroke="#5a4a2f" stroke-width="2" stroke-dasharray="2 3"/>');
        @l.push('  <text x="530" y="152" fill="#1a1512" font-family="Georgia, serif" font-size="14">x/ln x, a estimativa crua</text>');
        @l.push('  <g transform="rotate(-7 640 392)">');
        @l.push('  <rect x="548" y="374" width="184" height="36" fill="none" stroke="#a33327" stroke-width="3"/>');
        @l.push('  <text x="640" y="398" fill="#a33327" font-family="Courier New, monospace" font-size="16" font-weight="bold" text-anchor="middle">pi(10^6) = 78498</text>');
        @l.push('  </g>');
        @l.push('  <text x="40" y="398" fill="#1a1512" font-family="Courier New, monospace" font-size="13">ARA 362 — Teoria analítica dos números em Raku</text>');
        @l.push('</svg>');
        @l.join("\n") ~ "\n";
    }
}

Svg362;
