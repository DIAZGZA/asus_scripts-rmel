<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<!-- fibragpon-pagina -->
<head>
<meta http-equiv="X-UA-Compatible" content="IE=Edge"/>
<meta http-equiv="Content-Type" content="text/html; charset=utf-8"/>
<meta http-equiv="Pragma" content="no-cache"/>
<meta http-equiv="Expires" content="-1"/>
<link rel="shortcut icon" href="images/favicon.png"/>
<title>Fibra GPON (MA5671A)</title>
<link rel="stylesheet" type="text/css" href="index_style.css"/>
<link rel="stylesheet" type="text/css" href="form_style.css"/>
<script type="text/javascript" src="/js/jquery.js"></script>
<script type="text/javascript" src="/state.js"></script>
<script type="text/javascript" src="/general.js"></script>
<script type="text/javascript" src="/popup.js"></script>
<script type="text/javascript" src="/help.js"></script>
<script type="text/javascript" charset="utf-8" src="/user/fibragpon/comun.js?v=1.2.0"></script>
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
<g stroke="#7cc4ff" stroke-width="13" stroke-linecap="round">
<line x1="128" y1="54" x2="128" y2="202"/>
<line x1="54" y1="128" x2="202" y2="128"/>
<line x1="76" y1="76" x2="180" y2="180"/>
<line x1="180" y1="76" x2="76" y2="180"/>
</g>
<circle cx="128" cy="128" r="24" fill="#5fc98b"/>
</svg>
<span><span class="pf-head-t">Fibra GPON (MA5671A)</span><span class="pf-head-s">DIAZGZA · asus_scripts-rmel &#8599;</span></span>
</a>
<div style="margin:8px 0 10px" class="splitLine"></div>
<div class="pf">
<div class="pf-cab"><div id="c"></div><input type="button" class="button_gen" id="b_act" value="Actualizar"/></div>
<div class="pf-g" id="f"></div>
<h3>Anomalías de la fibra</h3><div id="an"></div>
<h3>Señal recibida en las últimas 24 h (dBm)</h3><div id="g1"></div>
<h3>Temperatura del módulo en las últimas 24 h (°C)</h3><div id="g2"></div>
<div class="pf-2"><div><h3>Módulo</h3><div id="m"></div></div><div><h3>Conexión con Movistar</h3><div id="w"></div></div></div>
<h3>Contadores desde que arrancó el módulo</h3><div id="k"></div>
<h3>Historial de avisos</h3><div id="ev"></div>
<h3>Gestión</h3><div class="pf-q" id="web"></div>
<div style="margin-top:8px"><input type="button" class="button_gen" id="b_web" value="Abrir su web"/> <input type="button" class="button_gen" id="b_bus" value="Buscar módulo"/> <input type="button" class="button_gen" id="b_rei" value="Reiniciar módulo"/></div>
<div id="pf_msg" role="status"></div>
</div>
</td></tr></table></td></tr></table></td>
<td width="10" align="center" valign="top">&nbsp;</td></tr></table>
</form>
<div id="footer"></div>
<script type="text/javascript">

var D = null, E = { 1: "Sin señal de la central", 2: "Esperando registro", 3: "Identificándose", 4: "Ajustando distancia", 5: "Registrado", 6: "Sincronía perdida", 7: "Bloqueado por la central" };
function pinta(j){
	D = j; var rx = j.rx, nr = rx === null ? "" : rx < -27 || rx > -8 ? "critico" : rx < -25 ? "aviso" : "ok";
	PF.id("c").textContent = "Lectura de las " + PF.hora(j.ts) + (j.metodo === "ddm" ? "  ·  datos leídos por el router, sin entrar en el módulo" : "") + "  ·  se repite cada 5 minutos";
	PF.id("pf_msg").textContent = Date.now() / 1000 - j.ts > 900 ? "Esta lectura es antigua: la tarea automática no está funcionando." : "";
	PF.id("f").innerHTML = PF.ficha("Estado", j.st === null ? "–" : "O" + j.st, "", j.st === null ? "sin acceso al módulo" : E[j.st] || "", j.st === null ? "" : j.st === 5 ? "ok" : "critico") +
		PF.ficha("Señal recibida", PF.n(rx, 2), "dBm", nr === "ok" ? "buena, entre -8 y -25" : nr === "aviso" ? "justa" : nr ? "fuera de rango" : "", nr) +
		PF.ficha("Señal emitida", PF.n(j.tx, 2), "dBm", "normal entre 0,5 y 5", j.tx === null ? "" : j.tx < .5 || j.tx > 5 ? "aviso" : "ok") +
		PF.ficha("Temperatura", PF.n(j.tl, 1), "°C", "máximo 85", j.tl === null ? "" : j.tl >= 85 ? "critico" : j.tl >= 70 ? "aviso" : "ok");
	PF.id("an").innerHTML = PF.avisos(j.an, "La fibra funciona con normalidad.");
	PF.grafica("g1", j.hist.map(function(x){ return [x[0], x[1]]; }), { t: "Señal recibida", u: "dBm", d: 1, min: 2, lim: [{ v: -27, t: "límite -27" }] });
	PF.grafica("g2", j.hist.map(function(x){ return [x[0], x[3]]; }), { t: "Temperatura", u: "°C", min: 10, lim: [{ v: 70, t: "aviso 70" }] });
	var en = { 3: "1 Gb/s", 4: "1 Gb/s fijo", 5: "2,5 Gb/s" };
	PF.id("m").innerHTML = PF.filas([["IP del módulo", j.ip], ["Interfaz del router", j["if"]], ["Enlace con el router", j.ln === null ? "–" : en[j.ln] || "Código " + j.ln], ["Encendido", PF.tiempo(j.up)], ["Número de serie", j.ser || "–"], ["Versión anunciada", j.fw || "–"], ["Corriente del láser", PF.n(j.bias, 2) + " mA"], ["Alimentación", PF.n(j.volt, 2) + " V"], ["Temperatura del chip", PF.n(j.tc, 1) + " °C"], ["Memoria libre", j.mf === null ? "–" : j.mf + " de " + j.mt + " MB"]]);
	PF.id("w").innerHTML = PF.filas([["Internet", j.wan.e === "2" ? "Conectado" : "Sin conexión"], ["Tipo", j.wan.p.toUpperCase()], ["IP pública", j.wan.ip], ["Puerta de enlace", j.wan.gw], ["Detecta luz", j.sg === null ? "–" : j.sg ? "Sí" : "No"], ["Reloj sincronizado", j.pll === null ? "–" : j.pll ? "Sí" : "No"], ["Errores nuevos", j.en === null ? "–" : PF.grande(j.en)]]);
	var c = j.c; PF.id("k").innerHTML = PF.filas([["Tramas recibidas", PF.grande(c.rxg)], ["Tramas enviadas", PF.grande(c.txg)], ["Tramas descartadas", PF.grande(c.drop)], ["Errores de bits (BIP)", PF.grande(c.bip)], ["Cabeceras dañadas (HEC)", PF.grande(c.hec)], ["Bloques FEC sin corregir", PF.grande(c.fec)], ["Mapa de subida dañado", PF.grande(c.bwm)]]);
	PF.id("ev").innerHTML = j.ev.length ? PF.filas(j.ev.slice().reverse().map(function(x){ return [PF.hora(x[0], 1) + "  " + PF.marca[x[1]][1], x[2]]; })) : "Todavía no hay avisos.";
	var u = "http://" + (j.lan || location.hostname) + ":" + j.webp + "/"; PF.id("b_web").value = j.web ? "Cerrar su web" : "Abrir su web"; PF.id("b_web").style.display = j.webok || j.web ? "" : "none";
	PF.id("web").innerHTML = !j.webok ? "Este módulo no tiene web propia: se gestiona solo por SSH." + (j.web ? " Cierra el acceso con el botón." : "") : j.web ? (j["if"] === "br0" ? "El módulo está en tu red local: " + PF.e(j.ip) : "Web del módulo, solo desde tu red: <a href=\"" + PF.e(u) + "\" target=\"_blank\" style=\"color:#7cc4ff\">" + PF.e(u) + "</a>") : "Puedes abrir la web propia del módulo, solo para tu red local. Si funciona bien, no cambies nada allí.";
}
function carga(){ PF.leer("fibra.json", pinta, function(){ if(!D) PF.id("pf_msg").textContent = "Todavía no hay datos. Configura el acceso por SSH en el router con: /jffs/addons/fibragpon/fibra-gpon.sh configurar"; }); }
function pide(b, a, s){ PF.pedir(b, a, "fibra.json", D ? D.ts : 0, pinta, s); }
function inicio(){
	show_menu(); document.form.current_page.value = document.form.next_page.value = location.pathname.substring(1);
	carga(); setInterval(carga, 30000);
	PF.id("b_act").onclick = function(){ pide(this, "fibragpon_fibra", 90); };
	PF.id("b_bus").onclick = function(){ pide(this, "fibragpon_buscar", 120); };
	PF.id("b_web").onclick = function(){ pide(this, D && D.web ? "fibragpon_web0" : "fibragpon_web1", 90); };
	PF.id("b_rei").onclick = function(){ if(confirm("Te quedarás sin internet, y sin TV ni teléfono si van por la fibra, de 1 a 3 minutos. ¿Reiniciar el módulo?")){ PF.orden("fibragpon_reiniciar"); PF.id("pf_msg").textContent = "Reinicio pedido. La próxima lectura saldrá en unos 5 minutos."; } };
}
</script>
</body>
</html>
