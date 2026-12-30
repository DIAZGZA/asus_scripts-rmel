<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<!-- panelkasa-pagina -->
<head>
<meta http-equiv="X-UA-Compatible" content="IE=Edge"/>
<meta http-equiv="Content-Type" content="text/html; charset=utf-8"/>
<meta http-equiv="Pragma" content="no-cache"/>
<meta http-equiv="Expires" content="-1"/>
<link rel="shortcut icon" href="images/favicon.png"/>
<title>Enchufes Kasa</title>
<link rel="stylesheet" type="text/css" href="index_style.css"/>
<link rel="stylesheet" type="text/css" href="form_style.css"/>
<script type="text/javascript" src="/js/jquery.js"></script>
<script type="text/javascript" src="/state.js"></script>
<script type="text/javascript" src="/general.js"></script>
<script type="text/javascript" src="/popup.js"></script>
<script type="text/javascript" src="/help.js"></script>
<script type="text/javascript" charset="utf-8" src="/user/panelkasa/comun.js?v=0.1.1"></script>
</head>
<body onload="inicio();">
<div id="TopBanner"></div>
<div id="Loading" class="popup_bg"></div>
<iframe name="hidden_frame" id="hidden_frame" src="" width="0" height="0" frameborder="0"></iframe>
<form method="post" name="form" action="/start_apply.htm" target="hidden_frame">
<input type="hidden" name="current_page" value=""/><input type="hidden" name="next_page" value=""/>
<input type="hidden" name="group_id" value=""/><input type="hidden" name="modified" value="0"/>
<input type="hidden" name="action_mode" value="apply"/><input type="hidden" name="action_wait" value=""/>
<input type="hidden" name="first_time" value=""/><input type="hidden" name="action_script" value=""/>
<table class="content" align="center" cellpadding="0" cellspacing="0"><tr>
<td width="17">&nbsp;</td>
<td valign="top" width="202"><div id="mainMenu"></div><div id="subMenu"></div></td>
<td valign="top"><div id="tabMenu" class="submenuBlock"></div>
<table width="98%" border="0" align="left" cellpadding="0" cellspacing="0"><tr><td align="left" valign="top">
<table width="760px" border="0" cellpadding="5" cellspacing="0" bordercolor="#6b8fa3" class="FormTitle" id="FormTitle"><tr><td bgcolor="#4D595D" valign="top">
<a class="pf-head" style="margin-top:8px" href="https://github.com/DIAZGZA/asus_scripts-rmel" target="_blank" rel="noopener" title="Abrir el repositorio en GitHub (DIAZGZA/asus_scripts-rmel)">
<svg width="46" height="46" viewBox="0 0 256 256" aria-hidden="true">
<circle cx="128" cy="128" r="96" fill="#242c30"/>
<path d="M128 60 L128 120" fill="none" stroke="#5fc98b" stroke-width="16" stroke-linecap="round"/>
<path d="M80 94 A64 64 0 1 0 176 94" fill="none" stroke="#7cc4ff" stroke-width="16" stroke-linecap="round"/>
</svg>
<span><span class="pf-head-t">Enchufes Kasa</span><span class="pf-head-s">DIAZGZA · asus_scripts-rmel &#8599;</span></span>
</a>
<div style="margin:8px 0 10px" class="splitLine"></div>
<div class="pf">
<div class="pf-cab"><div id="c"></div>
<input type="button" class="button_gen" id="b_act" value="Refrescar"/>
<input type="button" class="button_gen" id="b_disc" value="Buscar enchufes"/>
<input type="button" class="button_gen" id="b_upd" value="Buscar actualización"/></div>
<div id="upd" class="pf-q" style="margin-top:4px"></div>
<div class="pf-g" id="f"></div>
<h3>Anomalías</h3><div id="an"></div>
<h3>Enchufes</h3><div id="tabla"></div>
<div style="margin-top:8px" class="pf-mini">Añadir por IP: <input type="text" id="ipin" size="15" placeholder="192.168.0.50"/> <input type="button" class="button_gen" id="b_add" value="Añadir"/></div>
<h3>Consumo (W)</h3>
<div class="pf-mini" style="margin-bottom:4px">Enchufe: <select id="selg"></select></div>
<div id="g"><div class="pf-vacio">Sin datos de consumo todavía.</div></div>
<h3>Coste</h3>
<div class="pf-mini">Precio: <input type="number" id="eurin" step="0.001" min="0" size="6" style="width:80px"/> €/kWh <input type="button" class="button_gen" id="b_eur" value="Guardar"/></div>
<h3>Programaciones</h3><div id="prog"></div>
<div style="margin-top:8px" class="pf-mini">Enchufe <select id="pgdev"></select> a las <input type="time" id="pgh" value="23:00"/> <select id="pgacc"><option value="off">Apagar</option><option value="on">Encender</option></select> <input type="button" class="button_gen" id="b_prog" value="Añadir horario"/></div>
<h3>Watchdog (reinicia si un host no responde)</h3><div id="wd"></div>
<div style="margin-top:8px" class="pf-mini">Enchufe <select id="wddev"></select> vigila el host <input type="text" id="wdhost" size="15" placeholder="192.168.0.1"/> <input type="button" class="button_gen" id="b_wd" value="Añadir watchdog"/></div>
<div id="pf_msg" role="status"></div>
</div>
</td></tr></table></td></tr></table></td>
<td width="10" align="center" valign="top">&nbsp;</td></tr></table>
</form>
<div id="footer"></div>
<script type="text/javascript">
var D = null;
function vac(t){ return '<div class="pf-vacio">' + t + '</div>'; }
function ipev(ip){ return ip.replace(/\./g, "_"); }
function btn(a, i, txt){ return '<button type="button" class="pf-sw ' + (a == "on" ? "bon" : a == "off" ? "boff" : "") + '" data-a="' + a + '" data-i="' + i + '">' + txt + '</button>'; }
function fila(d){
	if(!d.online) return [PF.e(d.alias) + ' <span class="pf-mini">' + PF.e(d.ip) + '</span>', "–", { html: PF.pastilla("sin respuesta", "off") }, "–", "–", { html: btn("del", d.i, "Quitar") }];
	var est = PF.pastilla(d.on ? "ON" : "OFF", d.on ? "ok" : "off");
	var pot = d.em ? (PF.n(d.w, 1) + ' W <span class="pf-mini">' + PF.n(d.v, 0) + " V · " + PF.n(d.a, 2) + " A</span>") : "–";
	var hoy = (d.em && d.dia !== null) ? (PF.n(d.dia, 2) + ' kWh <span class="pf-mini">' + PF.n(d.eur_dia, 2) + " €</span>") : "–";
	var acc = (d.on ? btn("off", d.i, "Apagar") : btn("on", d.i, "Encender")) + btn("cycle", d.i, "Reiniciar") + btn("del", d.i, "Quitar");
	return [PF.e(d.alias) + ' <span class="pf-mini">' + PF.e(d.ip) + '</span>', PF.e(d.modelo || "–"), { html: est }, { html: pot }, { html: hoy }, { html: acc }];
}
function wireAcc(){
	var bs = document.querySelectorAll(".pf [data-a]");
	for(var k = 0; k < bs.length; k++) bs[k].onclick = function(){
		var a = this.getAttribute("data-a"), i = this.getAttribute("data-i");
		PF.pedir(this, "panelkasa_" + a + "_" + i, "kasa.json", D ? D.ts : 0, pinta, a == "cycle" ? 20 : 15);
	};
}
function opcionesDisp(sel){
	var cur = sel.value;
	sel.innerHTML = D.disp.filter(function(d){ return d.online; }).map(function(d){ return '<option value="' + d.i + '">' + PF.e(d.alias) + '</option>'; }).join("");
	if(cur) sel.value = cur;
}
function pintaGrafica(){
	var sel = PF.id("selg"); var i = sel.value;
	if(i === "" || !D.hist || !D.hist[i] || D.hist[i].length < 2){ PF.id("g").innerHTML = vac("La gráfica aparece cuando haya dos lecturas de ese enchufe."); return; }
	PF.grafica("g", D.hist[i], { t: "Potencia", u: "W", d: 0, cero: true, min: 5 });
}
function pinta(j){
	D = j; var s = j.disp, on = 0, wtot = 0, etot = 0, nem = 0;
	s.forEach(function(d){ if(d.on) on++; if(d.w !== null && d.w !== undefined) wtot += d.w; if(d.eur_dia !== null && d.eur_dia !== undefined) etot += d.eur_dia; if(d.em) nem++; });
	PF.id("c").textContent = "Panel Kasa v" + j.v + "  ·  " + s.length + " enchufe(s)  ·  lectura de las " + PF.hora(j.ts);
	PF.id("f").innerHTML =
		PF.ficha("Enchufes", s.length, "", "en la lista") +
		PF.ficha("Encendidos", on + " / " + s.length, "", "relé ON", on ? "ok" : "") +
		PF.ficha("Potencia total", PF.n(wtot, 1), "W", nem + " con medidor") +
		PF.ficha("Coste de hoy", PF.n(etot, 2), "€", "a " + PF.n(j.eur, 3) + " €/kWh");
	PF.id("an").innerHTML = PF.avisos(j.an, "Todo correcto: sin avisos.");
	PF.id("tabla").innerHTML = s.length ? PF.tabla(["Enchufe", "Modelo", "Estado", "Potencia", "Hoy", "Acciones"], s.map(fila)) : vac("No hay enchufes. Pulsa «Buscar enchufes» o añade una IP.");
	wireAcc();
	opcionesDisp(PF.id("selg")); opcionesDisp(PF.id("pgdev")); opcionesDisp(PF.id("wddev"));
	pintaGrafica();
	if(document.activeElement !== PF.id("eurin")) PF.id("eurin").value = j.eur;
	PF.id("prog").innerHTML = j.prog.length ? PF.tabla(["Enchufe", "Hora", "Acción", ""], j.prog.map(function(p, n){
		var d = s.filter(function(x){ return x.i == p.i; })[0];
		return [d ? PF.e(d.alias) : "#" + p.i, p.h.substr(0, 2) + ":" + p.h.substr(2, 2), p.acc == "on" ? "Encender" : "Apagar", { html: btn("progdel", n, "Quitar") }];
	})) : vac("Sin programaciones.");
	PF.id("wd").innerHTML = j.wd.length ? PF.tabla(["Enchufe", "Vigila host", ""], j.wd.map(function(w, n){
		var d = s.filter(function(x){ return x.i == w.i; })[0];
		return [d ? PF.e(d.alias) : "#" + w.i, PF.e(w.host), { html: btn("wddel", n, "Quitar") }];
	})) : vac("Sin watchdog.");
	wireAcc();
}
function carga(){ PF.leer("kasa.json", pinta, function(){ if(!D) PF.id("pf_msg").textContent = "Todavía no hay datos. La primera lectura tarda un momento."; }); }
var updTs = 0;
function pintaUpd(j){
	updTs = j.ts;
	if(j.hay){
		PF.id("upd").innerHTML = '<b style="color:#f5c04a">Hay una versión nueva: ' + PF.e(j.remoto) + '</b> (tienes ' + PF.e(j.local) + ') &nbsp;<input type="button" class="button_gen" id="b_go" value="Actualizar ahora"/>';
		PF.id("b_go").onclick = function(){ this.disabled = true; this.value = "Actualizando…"; PF.orden("panelkasa_actualizar"); PF.id("upd").innerHTML = "Actualizando… recarga la página (Ctrl+F5) en un minuto."; };
	} else if(j.remoto){ PF.id("upd").innerHTML = "Estás en la última versión (" + PF.e(j.local) + ")."; }
	else { PF.id("upd").innerHTML = "No se ha podido consultar el repositorio (¿sin internet?)."; }
}
function esIP(v){ return /^(\d{1,3}\.){3}\d{1,3}$/.test(v); }
function inicio(){
	show_menu(); document.form.current_page.value = document.form.next_page.value = location.pathname.substring(1);
	carga(); setInterval(carga, 20000);
	PF.id("b_act").onclick = function(){ PF.pedir(this, "panelkasa_datos", "kasa.json", D ? D.ts : 0, pinta); };
	PF.id("b_disc").onclick = function(){ PF.pedir(this, "panelkasa_discover", "kasa.json", D ? D.ts : 0, pinta, 120); };
	PF.id("b_upd").onclick = function(){ PF.pedir(this, "panelkasa_buscar", "buscar.json", updTs, pintaUpd); };
	PF.id("selg").onchange = pintaGrafica;
	PF.id("b_add").onclick = function(){ var ip = PF.id("ipin").value.replace(/\s/g, ""); if(!esIP(ip)){ PF.id("pf_msg").textContent = "IP no válida."; return; } PF.pedir(this, "panelkasa_add_" + ipev(ip), "kasa.json", D ? D.ts : 0, pinta, 20); };
	PF.id("b_eur").onclick = function(){ var v = PF.id("eurin").value.replace(",", "."); if(!/^\d*\.?\d+$/.test(v)){ PF.id("pf_msg").textContent = "Precio no válido."; return; } PF.pedir(this, "panelkasa_eur_" + v.replace(".", "_"), "kasa.json", D ? D.ts : 0, pinta); };
	PF.id("b_prog").onclick = function(){ var i = PF.id("pgdev").value, h = PF.id("pgh").value.replace(":", ""), a = PF.id("pgacc").value; if(i === "" || !/^\d{4}$/.test(h)){ PF.id("pf_msg").textContent = "Elige enchufe y hora."; return; } PF.pedir(this, "panelkasa_prog_" + i + "_" + h + "_" + a, "kasa.json", D ? D.ts : 0, pinta); };
	PF.id("b_wd").onclick = function(){ var i = PF.id("wddev").value, host = PF.id("wdhost").value.replace(/\s/g, ""); if(i === "" || !esIP(host)){ PF.id("pf_msg").textContent = "Elige enchufe y host válido."; return; } PF.pedir(this, "panelkasa_wd_" + i + "_" + ipev(host), "kasa.json", D ? D.ts : 0, pinta); };
}
</script>
</body>
</html>
