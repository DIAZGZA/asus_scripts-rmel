/* Panel Servicios - funciones comunes (base compartida con Panel Estado) */
var PF = {
	e: function(s){ return String(s === null || s === undefined ? "" : s).replace(/[&<>"']/g, function(c){ return "&#" + c.charCodeAt(0) + ";"; }); },
	id: function(i){ return document.getElementById(i); },
	n: function(v, d){ return v === null || v === undefined ? "–" : Number(v).toFixed(d || 0).replace(".", ","); },
	bits: function(v){ if(v === null) return "–"; var u = ["b/s","kb/s","Mb/s","Gb/s"], i = 0; while(v >= 1000 && i < 3){ v /= 1000; i++; } return PF.n(v, v < 10 && i > 1 ? 1 : 0) + " " + u[i]; },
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
	/* tabla de varias columnas: cab=["a","b"], filas=[["x","y"],...] */
	tabla: function(cab, filas){
		var h = '<table class="pf-t pf-tb"><tr>' + cab.map(function(c){ return '<th>' + PF.e(c) + '</th>'; }).join("") + '</tr>';
		return h + filas.map(function(r){ return '<tr>' + r.map(function(c){ return '<td>' + (c && c.html ? c.html : PF.e(c)) + '</td>'; }).join("") + '</tr>'; }).join("") + '</table>';
	},
	pastilla: function(txt, cls){ return '<span class="pf-p ' + (cls || "") + '">' + PF.e(txt) + '</span>'; },
	leer: function(f, ok, mal){
		var x = new XMLHttpRequest(); x.open("GET", "/user/panelservicios/" + f + "?_=" + Date.now());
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
		".pf-2{display:grid;grid-template-columns:1fr 1fr;gap:0 16px}.pf-t{width:100%;border-collapse:collapse}.pf-t th,.pf-t td{border-bottom:1px solid #566368;padding:5px 2px;text-align:left;font-weight:normal;vertical-align:top}.pf-t th{color:#c4cdd1;width:48%}.pf-tb th{width:auto}.pf-tb td{font-family:Consolas,monospace;font-size:12px}" +
		".pf-p{display:inline-block;padding:1px 7px;border-radius:9px;font-size:11px;background:#566368;color:#fff}.pf-p.ok{background:#2f6b47}.pf-p.aviso{background:#8a6516}.pf-p.off{background:#6b2f2f}.pf-p.mono{font-family:Consolas,monospace;background:#2b3337}" +
		".pf-vacio{background:#3a454a;padding:16px;text-align:center;color:#c4cdd1;border-radius:3px}#pf_msg{color:#f5c04a;min-height:18px;margin-top:6px}.pf input[disabled]{opacity:.6}.pf-logo{display:flex;align-items:center;gap:10px;margin-bottom:4px}.pf-logo img{height:34px}" +
		".pf-dp{background:#3a454a;border-radius:3px;margin-bottom:5px}.pf-dp>summary{list-style:none;cursor:pointer;padding:8px 11px;display:flex;align-items:center;gap:8px}.pf-dp>summary::-webkit-details-marker{display:none}.pf-dp>summary::before{content:'\\25B8';color:#8fbde8;font-size:11px}.pf-dp[open]>summary::before{content:'\\25BE'}.pf-pname{border-bottom:1px dotted #8fbde8;cursor:help}.pf-det{padding:2px 12px 12px 30px}.pf-det .pf-t th{width:34%;color:#c4cdd1}.pf-det .pf-t td{font-family:Consolas,monospace;font-size:12px}.pf-rep{margin-top:8px}" +
		".pf-head{display:flex;align-items:center;gap:12px;text-decoration:none;color:#fff;margin:2px 0 4px}.pf-head:hover .pf-head-t{text-decoration:underline}.pf-head:hover svg{filter:brightness(1.12)}.pf-head svg{flex:none}.pf-head-t{display:block;font-size:20px;font-weight:bold;color:#fff;line-height:1.15}.pf-head-s{display:block;font-size:11px;color:#8fbde8;margin-top:2px}"
};
(function(){ var s = document.createElement("style"); s.textContent = PF.css; document.head.appendChild(s); })();
