/* Panel Kasa - funciones comunes (base compartida del hub) */
var PF = {
	e: function(s){ return String(s === null || s === undefined ? "" : s).replace(/[&<>"']/g, function(c){ return "&#" + c.charCodeAt(0) + ";"; }); },
	id: function(i){ return document.getElementById(i); },
	n: function(v, d){ return v === null || v === undefined ? "–" : Number(v).toFixed(d || 0).replace(".", ","); },
	grande: function(v){ return v === null ? "–" : String(v).replace(/\B(?=(\d{3})+(?!\d))/g, "."); },
	tiempo: function(s){ if(s === null) return "–"; var d = Math.floor(s / 86400), h = Math.floor(s % 86400 / 3600), m = Math.floor(s % 3600 / 60); return d ? d + " d " + h + " h" : h ? h + " h " + m + " min" : m + " min"; },
	hora: function(t, dia){ var d = new Date(t * 1000), z = function(x){ return (x < 10 ? "0" : "") + x; }; return (dia ? z(d.getDate()) + "/" + z(d.getMonth() + 1) + " " : "") + z(d.getHours()) + ":" + z(d.getMinutes()); },
	marca: { critico: ["✕", "Crítico"], aviso: ["!", "Aviso"], info: ["i", "Info"], ok: ["✓", "Bien"] },
	ficha: function(t, v, u, s, n){ return '<div class="pf-f ' + (n || "") + '"><div class="pf-ft">' + PF.e(t) + '</div><div class="pf-fv">' + PF.e(v) + (u ? ' <small>' + PF.e(u) + '</small>' : '') + '</div><div class="pf-fs">' + PF.e(s || "") + '</div></div>'; },
	avisos: function(l, vacio){
		if(!l.length) return '<div class="pf-a ok"><b class="pf-m">✓</b><div>' + PF.e(vacio) + '</div></div>';
		var o = { critico: 0, aviso: 1, info: 2 };
		return l.slice().sort(function(a, b){ return o[a.n] - o[b.n]; }).map(function(x){
			return '<div class="pf-a ' + x.n + '"><b class="pf-m" title="' + PF.marca[x.n][1] + '">' + PF.marca[x.n][0] + '</b><div><b>' + PF.e(x.t) + '</b><br>' + PF.e(x.d) + '<div class="pf-q">' + PF.e(x.a) + '</div></div></div>';
		}).join("");
	},
	filas: function(l){ return '<table class="pf-t">' + l.map(function(r){ return '<tr><th>' + PF.e(r[0]) + '</th><td>' + PF.e(r[1]) + '</td></tr>'; }).join("") + '</table>'; },
	tabla: function(cab, filas){
		var h = '<table class="pf-t pf-tb"><tr>' + cab.map(function(c){ return '<th>' + PF.e(c) + '</th>'; }).join("") + '</tr>';
		return h + filas.map(function(r){ return '<tr>' + r.map(function(c){ return '<td>' + (c && c.html ? c.html : PF.e(c)) + '</td>'; }).join("") + '</tr>'; }).join("") + '</table>';
	},
	pastilla: function(txt, cls){ return '<span class="pf-p ' + (cls || "") + '">' + PF.e(txt) + '</span>'; },
	grafica: function(el, p, o){
		el = PF.id(el); var v = p.filter(function(x){ return x[1] !== null; });
		if(v.length < 2){ el.innerHTML = '<div class="pf-vacio">La gráfica aparece cuando haya dos lecturas, en unos minutos.</div>'; return; }
		var W = 720, H = 150, L = 48, R = 12, T = 12, B = 22, ys = v.map(function(x){ return x[1]; });
		var a = Math.min.apply(0, ys), b = Math.max.apply(0, ys), m = o.min || 1;
		if(b - a < m){ var c = (a + b) / 2; a = c - m / 2; b = c + m / 2; }
		if(o.cero){ a = 0; }
		var pad = (b - a) * .08; if(!o.cero) a -= pad; b += pad;
		var t0 = p[0][0], t1 = p[p.length - 1][0], X = function(t){ return L + (W - L - R) * (t - t0) / (t1 - t0 || 1); }, Y = function(y){ return T + (H - T - B) * (b - y) / (b - a); };
		var s = '<svg viewBox="0 0 ' + W + ' ' + H + '" role="img" aria-label="' + PF.e(o.t) + '">', i, d = "", corte = true;
		for(i = 0; i < 3; i++){ var y = a + (b - a) * i / 2; s += '<line x1="' + L + '" x2="' + (W - R) + '" y1="' + Y(y) + '" y2="' + Y(y) + '" class="g"/><text x="' + (L - 6) + '" y="' + (Y(y) + 4) + '" text-anchor="end">' + PF.n(y, o.d || 0) + '</text>'; }
		p.forEach(function(x, k){ if(x[1] === null){ corte = true; return; } if(k && x[0] - p[k - 1][0] > 900) corte = true; d += (corte ? "M" : "L") + X(x[0]).toFixed(1) + " " + Y(x[1]).toFixed(1); corte = false; });
		s += '<path d="' + d + '" class="s"/><text x="' + L + '" y="' + (H - 5) + '">' + PF.hora(t0, t1 - t0 > 80000) + '</text><text x="' + (W - R) + '" y="' + (H - 5) + '" text-anchor="end">' + PF.hora(t1) + '</text><g class="c" style="display:none"><line y1="' + T + '" y2="' + (H - B) + '" class="x"/><circle r="4"/></g></svg><div class="pf-lee">&nbsp;</div>';
		el.innerHTML = s;
		var svg = el.firstChild, g = svg.querySelector(".c"), lee = el.lastChild;
		svg.onmousemove = svg.ontouchmove = svg.ontouchstart = function(ev){
			var q = svg.getBoundingClientRect(), cx = ((ev.touches ? ev.touches[0].clientX : ev.clientX) - q.left) * W / q.width, best = v[0];
			v.forEach(function(x){ if(Math.abs(X(x[0]) - cx) < Math.abs(X(best[0]) - cx)) best = x; });
			g.style.display = ""; g.setAttribute("transform", "translate(" + X(best[0]) + ",0)"); g.querySelector("circle").setAttribute("cy", Y(best[1]));
			lee.textContent = PF.hora(best[0], 1) + "  ·  " + PF.n(best[1], o.d === undefined ? 0 : Math.max(o.d, 1)) + " " + o.u;
		};
		svg.onmouseleave = function(){ g.style.display = "none"; lee.innerHTML = "&nbsp;"; };
	},
	leer: function(f, ok, mal){
		var x = new XMLHttpRequest(); x.open("GET", "/user/panelkasa/" + f + "?_=" + Date.now());
		x.onload = function(){ var j = null; try { j = JSON.parse(x.responseText); } catch(e){} if(x.status === 200 && j) ok(j); else if(mal) mal(); };
		x.onerror = function(){ if(mal) mal(); }; x.send();
	},
	orden: function(a){ document.form.action_script.value = "start_" + a; document.form.submit(); },
	pedir: function(btn, a, f, ts, ok, seg){
		var txt = btn.value, fin = Date.now() + (seg || 60) * 1000; btn.disabled = true; btn.value = "Un momento…"; PF.orden(a);
		(function mira(){ setTimeout(function(){ PF.leer(f, function(j){ if(j.ts > ts){ btn.disabled = false; btn.value = txt; ok(j); } else sigue(); }, sigue); }, 2000);
			function sigue(){ if(Date.now() < fin) mira(); else { btn.disabled = false; btn.value = txt; PF.id("pf_msg").textContent = "El router no ha contestado a tiempo. Prueba otra vez en un minuto."; } } })();
	},
	css: ".pf{color:#fff;font:13px/1.45 Arial,Helvetica,sans-serif;width:740px}.pf h3{font-size:14px;margin:20px 0 8px;color:#fff}.pf-cab{display:flex;align-items:center;gap:10px;flex-wrap:wrap}.pf-cab>div:first-child{flex:1;color:#c4cdd1}" +
		".pf-g{display:grid;grid-template-columns:repeat(4,1fr);gap:8px;margin-top:12px}.pf-f{background:#3a454a;border-left:3px solid #66757c;padding:9px 11px;border-radius:3px}.pf-ft,.pf-fs{color:#c4cdd1;font-size:12px;min-height:17px}.pf-fv{font-size:21px;font-weight:bold;margin:2px 0;white-space:nowrap}.pf-fv small{font-size:12px;font-weight:normal}" +
		".pf-f.ok{border-color:#5fc98b}.pf-f.aviso{border-color:#f5c04a}.pf-f.critico{border-color:#ff7b72}.pf-a{display:flex;gap:10px;background:#3a454a;padding:9px 11px;margin-bottom:6px;border-radius:3px}.pf-m{flex:none;width:20px;height:20px;line-height:20px;text-align:center;border-radius:50%;color:#1c2427;background:#8fbde8}.pf-a.ok .pf-m{background:#5fc98b}.pf-a.aviso .pf-m{background:#f5c04a}.pf-a.critico .pf-m{background:#ff7b72}.pf-q{color:#c4cdd1;margin-top:2px}" +
		".pf-t{width:100%;border-collapse:collapse}.pf-t th,.pf-t td{border-bottom:1px solid #566368;padding:6px 3px;text-align:left;font-weight:normal;vertical-align:middle}.pf-t th{color:#c4cdd1}.pf-tb th{width:auto}" +
		".pf-p{display:inline-block;padding:1px 8px;border-radius:9px;font-size:11px;background:#566368;color:#fff}.pf-p.ok{background:#2f6b47}.pf-p.aviso{background:#8a6516}.pf-p.off{background:#6b2f2f}.pf-p.mono{font-family:Consolas,monospace;background:#2b3337}" +
		".pf svg{width:100%;display:block;background:#3a454a;border-radius:3px}.pf svg text{fill:#c4cdd1;font-size:11px}.pf .g{stroke:#566368}.pf .s{fill:none;stroke:#7cc4ff;stroke-width:2}.pf .x{stroke:#c4cdd1}.pf circle{fill:#7cc4ff;stroke:#1c2427}.pf-lee{height:18px;color:#c4cdd1;font-size:12px}.pf-vacio{background:#3a454a;padding:22px;text-align:center;color:#c4cdd1;border-radius:3px}" +
		".pf .bon{background:#2f6b47}.pf .boff{background:#6b2f2f}.pf-sw{cursor:pointer;border:0;color:#fff;border-radius:4px;padding:3px 10px;font-size:12px;margin-right:4px}.pf-mini{font-size:11px;color:#c4cdd1}.pf select,.pf input[type=text],.pf input[type=number]{background:#2b3337;color:#fff;border:1px solid #66757c;border-radius:3px;padding:3px 5px}" +
		"#pf_msg{color:#f5c04a;min-height:18px;margin-top:6px}.pf input[disabled]{opacity:.6}" +
		".pf-head{display:flex;align-items:center;gap:12px;text-decoration:none;color:#fff;margin:2px 0 4px}.pf-head:hover .pf-head-t{text-decoration:underline}.pf-head:hover svg{filter:brightness(1.12)}.pf-head svg{flex:none;width:46px;background:none}.pf-head-t{display:block;font-size:20px;font-weight:bold;color:#fff;line-height:1.15}.pf-head-s{display:block;font-size:11px;color:#8fbde8;margin-top:2px}"
};
(function(){ var s = document.createElement("style"); s.textContent = PF.css; document.head.appendChild(s); })();
