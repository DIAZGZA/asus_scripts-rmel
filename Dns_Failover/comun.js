/* DNS FaiLover - funciones comunes (base compartida del hub asus_scripts-rmel) */
var PF = {
	e: function(s){ return String(s === null || s === undefined ? "" : s).replace(/[&<>"']/g, function(c){ return "&#" + c.charCodeAt(0) + ";"; }); },
	id: function(i){ return document.getElementById(i); },
	n: function(v, d){ return v === null || v === undefined ? "–" : Number(v).toFixed(d || 0).replace(".", ","); },
	hora: function(t, dia){ if(!t) return "–"; var d = new Date(t * 1000), z = function(x){ return (x < 10 ? "0" : "") + x; }; return (dia ? z(d.getDate()) + "/" + z(d.getMonth() + 1) + " " : "") + z(d.getHours()) + ":" + z(d.getMinutes()); },
	desde: function(t){ if(!t) return "nunca"; var s = Math.floor(Date.now() / 1000) - t; if(s < 8) return "hace un momento"; if(s < 60) return "hace " + s + " s"; if(s < 3600) return "hace " + Math.floor(s / 60) + " min"; if(s < 86400) return "hace " + Math.floor(s / 3600) + " h"; return "hace " + Math.floor(s / 86400) + " d"; },
	marca: { critico: ["✕", "Crítico"], aviso: ["!", "Aviso"], info: ["i", "Info"], ok: ["✓", "Bien"] },
	avisos: function(l, vacio){
		if(!l || !l.length) return '<div class="pf-a ok"><b class="pf-m">✓</b><div>' + PF.e(vacio) + '</div></div>';
		var o = { critico: 0, aviso: 1, info: 2 };
		return l.slice().sort(function(a, b){ return o[a.n] - o[b.n]; }).map(function(x){
			return '<div class="pf-a ' + x.n + '"><b class="pf-m" title="' + PF.marca[x.n][1] + '">' + PF.marca[x.n][0] + '</b><div><b>' + PF.e(x.t) + '</b><br>' + PF.e(x.d) + (x.a ? '<div class="pf-q">' + PF.e(x.a) + '</div>' : '') + '</div></div>';
		}).join("");
	},
	tabla: function(cab, filas){
		var h = '<table class="pf-t pf-tb"><tr>' + cab.map(function(c){ return '<th>' + (c && c.html ? c.html : PF.e(c)) + '</th>'; }).join("") + '</tr>';
		return h + filas.map(function(r){ return '<tr>' + r.map(function(c){ return '<td>' + (c && c.html ? c.html : PF.e(c)) + '</td>'; }).join("") + '</tr>'; }).join("") + '</table>';
	},
	th: function(txt, tip){ return { html: PF.e(txt) + PF.ayuda(tip) }; },
	ayuda: function(t){ return '<span class="pf-i" tabindex="0" role="img" aria-label="ayuda" data-tip="' + PF.e(t) + '">i</span>'; },
	pastilla: function(txt, cls){ return '<span class="pf-p ' + (cls || "") + '">' + PF.e(txt) + '</span>'; },
	leer: function(f, ok, mal){
		var x = new XMLHttpRequest(); x.open("GET", "/user/dnsfailover/" + f + "?_=" + Date.now());
		x.onload = function(){ var j = null; try { j = JSON.parse(x.responseText); } catch(e){} if(x.status === 200 && j) ok(j); else if(mal) mal(); };
		x.onerror = function(){ if(mal) mal(); }; x.send();
	},
	orden: function(a){ document.form.action_script.value = "start_" + a; document.form.submit(); },
	css: ".pf{color:#fff;font:13px/1.45 Arial,Helvetica,sans-serif;width:780px}.pf h3{font-size:14px;margin:18px 0 8px;color:#fff}" +
		".pf-q{color:#c4cdd1;margin-top:2px}.pf-a{display:flex;gap:10px;background:#3a454a;padding:9px 11px;margin-bottom:6px;border-radius:3px}.pf-m{flex:none;width:20px;height:20px;line-height:20px;text-align:center;border-radius:50%;color:#1c2427;background:#8fbde8}.pf-a.ok .pf-m{background:#5fc98b}.pf-a.aviso .pf-m{background:#f5c04a}.pf-a.critico .pf-m{background:#ff7b72}" +
		".pf-t{width:100%;border-collapse:collapse}.pf-t th,.pf-t td{border-bottom:1px solid #566368;padding:5px 2px;text-align:left;font-weight:normal;vertical-align:top}.pf-t th{color:#c4cdd1}.pf-tb td{font-family:Consolas,monospace;font-size:12px}" +
		".pf-p{display:inline-block;padding:1px 7px;border-radius:9px;font-size:11px;background:#566368;color:#fff}.pf-p.ok{background:#2f6b47}.pf-p.aviso{background:#8a6516}.pf-p.off{background:#6b2f2f}.pf-p.mono{font-family:Consolas,monospace;background:#2b3337}" +
		".pf-vacio{background:#3a454a;padding:16px;text-align:center;color:#c4cdd1;border-radius:3px}#pf_msg{color:#f5c04a;min-height:18px;margin-top:6px}.pf input[disabled]{opacity:.6}" +
		".pf-i{display:inline-block;width:14px;height:14px;line-height:14px;text-align:center;border-radius:50%;background:#566368;color:#dfe7ea;font:italic bold 10px Georgia,'Times New Roman',serif;cursor:help;margin-left:4px;position:relative;vertical-align:middle}.pf-i:hover,.pf-i:focus{background:#8fbde8;color:#1c2427;outline:none}" +
		".pf-i:hover::after,.pf-i:focus::after{content:attr(data-tip);position:absolute;left:50%;bottom:160%;transform:translateX(-50%);width:220px;background:#1c2427;color:#eef3f5;border:1px solid #66757c;border-radius:5px;padding:7px 9px;font:normal 11px/1.4 Arial,Helvetica,sans-serif;text-align:left;white-space:normal;z-index:60;box-shadow:0 3px 10px rgba(0,0,0,.45);pointer-events:none}" +
		".pf-card{background:#34403f;border:1px solid #4a5a58;border-radius:5px;padding:12px 14px;margin:10px 0}.pf-card h3{margin-top:0}" +
		".pf-dp{background:#3a454a;border-radius:3px;margin:6px 0}.pf-dp>summary{list-style:none;cursor:pointer;padding:8px 11px;display:flex;align-items:center;gap:8px}.pf-dp>summary::-webkit-details-marker{display:none}.pf-dp>summary::before{content:'\\25B8';color:#8fbde8;font-size:11px}.pf-dp[open]>summary::before{content:'\\25BE'}.pf-det{padding:2px 12px 12px 14px}" +
		".pf-head{display:flex;align-items:center;gap:12px;text-decoration:none;color:#fff;margin:2px 0 8px}.pf-head svg{flex:none}.pf-head-t{display:block;font-size:20px;font-weight:bold;color:#fff;line-height:1.15}.pf-head-s{display:block;font-size:11px;color:#8fbde8;margin-top:2px}" +
		".pf-f{display:grid;grid-template-columns:repeat(4,1fr);gap:8px;margin:8px 0}.pf-fi{background:#3a454a;border-left:3px solid #66757c;padding:9px 11px;border-radius:3px}.pf-fi.ok{border-color:#5fc98b}.pf-fi.off{border-color:#ff7b72}.pf-ft{color:#c4cdd1;font-size:11px}.pf-fv{font-size:16px;font-weight:bold;margin-top:2px;word-break:break-all}" +
		".pf-row{display:flex;gap:10px;align-items:center;margin:6px 0;flex-wrap:wrap}.pf-row label{min-width:150px;color:#c4cdd1}.pf input,.pf select{background:#2b3337;color:#fff;border:1px solid #566368;border-radius:3px;padding:4px 6px}.pf input[type=button]{background:#4a5a58;cursor:pointer;padding:5px 12px}"
};
(function(){ var s = document.createElement("style"); s.textContent = PF.css; document.head.appendChild(s); })();
