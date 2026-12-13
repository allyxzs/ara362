# pagina.raku - a gazeta: manchete, colunas, cotacoes dos primos.
# Sem efeitos: papel jornal, filetes, capitular, carimbo de redacao.

class Pagina362 {
    method html() {
        q:to/FIM/;
        <!DOCTYPE html>
        <html lang="pt-BR"><head><meta charset="utf-8">
        <title>Gazeta dos Primos — ARA 362</title>
        <style>
        body{background:#e6d9b8;color:#1a1512;font-family:Georgia,serif;margin:0;padding:26px 14px}
        .folha{max-width:880px;margin:0 auto;background:#f3ead2;border:2px solid #1a1512;padding:26px 40px 34px}
        .cabecalho{text-align:center;border-bottom:4px double #1a1512;padding-bottom:12px}
        .edicao{font-family:"Courier New",monospace;font-size:13px;letter-spacing:2px;text-transform:uppercase}
        h1{font-size:52px;margin:8px 0 2px;letter-spacing:1px}
        .slogan{font-style:italic;font-size:18px;margin:0}
        .dateline{display:flex;justify-content:space-between;font-family:"Courier New",monospace;font-size:13px;border-top:1px solid #1a1512;border-bottom:1px solid #1a1512;padding:5px 0;margin-top:14px}
        h2{font-size:26px;margin:26px 0 8px;line-height:1.2}
        .colunas{column-count:2;column-gap:34px;column-rule:1px solid #c9b98f}
        p{line-height:1.6;font-size:16px;text-align:justify;margin:0 0 12px}
        p.primeiro::first-letter{font-size:52px;float:left;line-height:0.85;padding:4px 8px 0 0;font-weight:bold}
        table{border-collapse:collapse;width:100%;font-family:"Courier New",monospace;font-size:14px;margin:10px 0}
        caption{font-family:Georgia,serif;font-style:italic;font-size:15px;padding-bottom:6px}
        td,th{border-bottom:1px solid #c9b98f;padding:6px 8px;text-align:right}
        th{border-top:2px solid #1a1512;border-bottom:2px solid #1a1512}
        td:first-child,th:first-child{text-align:left}
        label{font-family:"Courier New",monospace;font-size:14px;display:block;margin:14px 0 5px}
        select,input{font-family:"Courier New",monospace;font-size:15px;background:#fbf6e3;border:1px solid #1a1512;padding:7px 9px;color:#1a1512}
        button{font-family:"Courier New",monospace;font-size:15px;font-weight:bold;background:#1a1512;color:#f3ead2;border:1px solid #1a1512;padding:9px 18px;margin-top:18px;cursor:pointer}
        button:active{background:#a33327}
        #resultado{font-family:"Courier New",monospace;font-size:14px;line-height:1.65;background:#fbf6e3;border:1px solid #c9b98f;padding:16px 18px;white-space:pre-wrap;min-height:66px;margin-top:20px}
        .carimbo{display:inline-block;border:3px solid #a33327;color:#a33327;font-family:"Courier New",monospace;font-weight:bold;font-size:16px;padding:6px 14px;transform:rotate(-6deg);margin:20px 0 4px}
        .rodape{font-family:"Courier New",monospace;font-size:13px;border-top:1px solid #c9b98f;margin-top:28px;padding-top:12px}
        img{max-width:100%;border:1px solid #c9b98f;margin-top:14px}
        </style></head><body>
        <div class="folha">
        <div class="cabecalho">
        <div class="edicao">Família ARA · edição nº 362 · allyxzs</div>
        <h1>Gazeta dos Primos</h1>
        <p class="slogan">"Os primos, em média."</p>
        <div class="dateline"><span>Teoria analítica dos números</span><span>em Raku</span><span>preço: um crivo</span></div>
        </div>
        <h2>Contados um a um, os primos obedecem à média</h2>
        <div class="colunas">
        <p class="primeiro">Ninguém sabe dizer onde cai o próximo primo, mas a contagem total é de uma regularidade espantosa: até x há cerca de x/ln x primos, e a integral logarítmica li(x) acerta ainda melhor. Esta edição confere a manchete com um crivo de Eratóstenes até um milhão, sem amostragem: π(10⁶) = 78.498, contra li(10⁶) ≈ 78.627,5.</p>
        <p>Na seção de Chebyshev, ψ(x) — que pesa cada potência de primo pelo seu logaritmo — acompanha x de perto: em um milhão, ψ(x)/x ≈ 0,99959. É essa a forma que o teorema dos números primos assume quando a redação quer somas, e não contagens.</p>
        <p>Já a função de Mertens, soma dos μ(n), oscila sem pressa: M(10⁶) = 212. E a soma de μ(n)/n rasteja para zero, como manda a hipótese de Riemann em linguagem de somas — aqui só conferimos o fato numérico, sem alegar prova alguma.</p>
        </div>
        <img src="/api/grafico.svg" alt="Gráfico de pi(x), li(x) e x/ln x até um milhão">
        <table>
        <caption>Cotações dos primos (fechamento do crivo)</caption>
        <tr><th>x</th><th>π(x)</th><th>x/ln x</th><th>li(x)</th><th>π(x) − li(x)</th></tr>
        <tr><td>100</td><td>25</td><td>21,7</td><td>30,1</td><td>−5,1</td></tr>
        <tr><td>1.000</td><td>168</td><td>144,8</td><td>177,6</td><td>−9,6</td></tr>
        <tr><td>10.000</td><td>1.229</td><td>1.085,7</td><td>1.246,1</td><td>−17,1</td></tr>
        <tr><td>100.000</td><td>9.592</td><td>8.685,9</td><td>9.629,8</td><td>−37,8</td></tr>
        <tr><td>1.000.000</td><td>78.498</td><td>72.382,4</td><td>78.627,5</td><td>−129,5</td></tr>
        </table>
        <h2>Consultar a redação</h2>
        <p>Escolha a seção e o parâmetro. A resposta vem da API local, calculada na hora pelo núcleo Raku.</p>
        <form id="consulta">
        <label for="secao">Seção</label>
        <select id="secao" name="secao">
        <option value="pi">π(x) e li(x): contagem de primos</option>
        <option value="chebyshev">θ(x) e ψ(x) de Chebyshev</option>
        <option value="mertens">M(x) de Mertens</option>
        <option value="zeta">ζ(s) e η(s)</option>
        <option value="gemeos">Primos gêmeos e Brun</option>
        <option value="goldbach">Partições de Goldbach</option>
        </select>
        <label for="parametro" id="rotulo">Parâmetro (x até 1000000)</label>
        <input id="parametro" name="parametro" type="text" value="1000000">
        <br><button type="submit">Consultar</button>
        </form>
        <div id="resultado">A resposta da redação aparece aqui, datilografada.</div>
        <div class="carimbo">conferido no crivo</div>
        <div class="rodape">ARA 362 · Rakudo · servidor local em 127.0.0.1:3620 · API: /api/pi?x=1000000 · /api/chebyshev?x=1000 · /api/mertens?x=10000 · /api/zeta?s=2 · /api/gemeos?x=100000 · /api/goldbach?n=100 · /api/grafico.svg</div>
        </div>
        <script>
        var rotulos={pi:"Parâmetro (x até 1000000)",chebyshev:"Parâmetro (x até 1000000)",mertens:"Parâmetro (x até 1000000)",zeta:"Parâmetro (s, ex.: 2, 3, 0.5)",gemeos:"Parâmetro (x até 1000000)",goldbach:"Parâmetro (n par até 1000000)"};
        var secao=document.getElementById("secao"),parametro=document.getElementById("parametro"),rotulo=document.getElementById("rotulo"),resultado=document.getElementById("resultado");
        secao.addEventListener("change",function(){rotulo.textContent=rotulos[secao.value];});
        document.getElementById("consulta").addEventListener("submit",function(ev){ev.preventDefault();var s=secao.value,v=parametro.value,url;
        if(s==="zeta")url="/api/zeta?s="+v;else if(s==="goldbach")url="/api/goldbach?n="+v;else url="/api/"+s+"?x="+v;
        resultado.textContent="consultando a redação...";
        fetch(url).then(function(r){return r.json();}).then(function(j){var linhas=[];for(var k in j){linhas.push(k+": "+j[k]);}resultado.textContent=linhas.join("\n");}).catch(function(e){resultado.textContent="erro na consulta: "+e;});});
        </script></body></html>
        FIM
    }
}

Pagina362;
