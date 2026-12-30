<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<!-- panelestado-pagina -->
<head>
<meta http-equiv="X-UA-Compatible" content="IE=Edge"/>
<meta http-equiv="Content-Type" content="text/html; charset=utf-8"/>
<meta http-equiv="Pragma" content="no-cache"/>
<meta http-equiv="Expires" content="-1"/>
<link rel="shortcut icon" href="images/favicon.png"/>
<title>Estado del router</title>
<link rel="stylesheet" type="text/css" href="index_style.css"/>
<link rel="stylesheet" type="text/css" href="form_style.css"/>
<script type="text/javascript" src="/js/jquery.js"></script>
<script type="text/javascript" src="/state.js"></script>
<script type="text/javascript" src="/general.js"></script>
<script type="text/javascript" src="/popup.js"></script>
<script type="text/javascript" src="/help.js"></script>
<script type="text/javascript" charset="utf-8" src="/user/panelestado/comun.js?v=1.2.0"></script>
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
<path d="M58 158 A80 80 0 0 1 198 158" fill="none" stroke="#7cc4ff" stroke-width="16" stroke-linecap="round"/>
<line x1="128" y1="150" x2="170" y2="104" stroke="#5fc98b" stroke-width="13" stroke-linecap="round"/>
<circle cx="128" cy="150" r="13" fill="#5fc98b"/>
</svg>
<span><span class="pf-head-t">Estado del router</span><span class="pf-head-s">DIAZGZA · asus_scripts-rmel &#8599;</span></span>
</a>
<div style="margin:8px 0 10px" class="splitLine"></div>
<div class="pf">
<div class="pf-cab"><div id="c"></div><input type="button" class="button_gen" id="b_act" value="Actualizar"/></div>
<div class="pf-g" id="f"></div>
<h3>Anomalías</h3><div id="an"></div>
<h3>Mejoras recomendadas</h3><div id="re"></div>
<h3>Latencia en las últimas 24 h (ms)</h3><div id="g1"></div>
<h3>Uso de CPU en las últimas 24 h (%)</h3><div id="g2"></div>
<div class="pf-2"><div><h3>Conexión</h3><div id="w"></div></div><div><h3>WiFi y puertos</h3><div id="r"></div></div></div>
<h3>Procesos que más CPU gastan</h3><div id="p"></div>
<h3>Historial de avisos</h3><div id="ev"></div>
<h3>Informe para analizar</h3><div class="pf-q">Reúne ajustes y registro sin contraseñas, y oculta IP públicas, MAC y nombres de WiFi. Léelo antes de compartirlo.</div>
<input type="button" class="button_gen" id="b_inf" value="Crear informe" style="margin-top:8px"/> <input type="button" class="button_gen" id="b_cop" value="Copiar" style="display:none"/>
<textarea id="inf" readonly="readonly" aria-label="Informe" style="display:none"></textarea>
<div id="pf_msg" role="status"></div>
</div>
</td></tr></table></td></tr></table></td>
<td width="10" align="center" valign="top">&nbsp;</td></tr></table>
</form>
<div id="footer"></div>
<script type="text/javascript">

var D = null, ahora = 0;
function n(v, a, c){ return v === null ? "" : v >= c ? "critico" : v >= a ? "aviso" : "ok"; }
function pinta(j){
	D = j; var w = j.wan, con = w.e === "2", viejo = Date.now() / 1000 - j.ts > 240;
	PF.id("c").textContent = j.modelo + "  ·  Merlin " + j.fw + "  ·  encendido " + PF.tiempo(j.up) + "  ·  lectura de las " + PF.hora(j.ts);
	PF.id("pf_msg").textContent = viejo ? "Esta lectura es antigua: la tarea automática no está funcionando." : "";
	PF.id("f").innerHTML = PF.ficha("Internet", con ? "Conectado" : "Sin conexión", "", w.p.toUpperCase(), con ? "ok" : "critico") +
		PF.ficha("Latencia", PF.n(w.lat), "ms", "pérdida " + w.perd + " %", w.lat === null ? "critico" : w.perd >= 50 ? "critico" : w.perd || w.lat >= 80 ? "aviso" : "ok") +
		PF.ficha("Bajada", PF.bits(w.rx), "", "media del último minuto") + PF.ficha("Subida", PF.bits(w.tx), "", "media del último minuto") +
		PF.ficha("CPU", PF.n(j.cpu), "%", "carga " + PF.n(j.carga, 2) + " en " + j.nuc + " núcleos", n(j.cpu, 85, 101)) +
		PF.ficha("Memoria", PF.n(j.ram), "%", "libres " + j.raml + " de " + j.ramt + " MB", n(j.ram, 85, 92)) +
		PF.ficha("Temperatura CPU", PF.n(j.tcpu), "°C", "aviso a partir de 90", n(j.tcpu, 90, 100)) +
		PF.ficha("Equipos en la red", j.cli, "", PF.grande(j.conn) + " conexiones abiertas");
	PF.id("an").innerHTML = PF.avisos(j.an, "No se detecta ninguna anomalía.");
	PF.id("re").innerHTML = PF.avisos(j.re, "La configuración revisada está bien.");
	PF.grafica("g1", j.hist.map(function(x){ return [x[0], x[4]]; }), { t: "Latencia", u: "ms", min: 10 });
	PF.grafica("g2", j.hist.map(function(x){ return [x[0], x[1]]; }), { t: "Uso de CPU", u: "%", cero: 1, min: 20 });
	PF.id("w").innerHTML = PF.filas([["IP pública", w.ip], ["Interfaz", w["if"]], ["Respuesta DNS", w.dns === null ? "No responde" : w.dns + " ms"], ["Tabla de conexiones", PF.grande(j.conn) + " de " + PF.grande(j.connm)], ["Almacenamiento JFFS", j.jffs + " %"]]);
	PF.id("r").innerHTML = PF.filas(j.wifi.map(function(x){ return [x.b + ", canal " + x.c, x.n + " equipos" + (x.f ? ", " + x.f + " con mala señal" : "") + (x.t ? ", " + x.t + " °C" : "")]; }).concat(j.puertos.map(function(x){ return ["Puerto " + x[0], x[1] ? (x[1] >= 1000 ? PF.n(x[1] / 1000, x[1] % 1000 ? 1 : 0) + " Gb/s" : x[1] + " Mb/s") : "Sin enlace"]; })));
	PF.id("p").innerHTML = j.procs.length ? PF.filas(j.procs.map(function(x){ return [x[0], PF.n(x[1], 1) + " % de un núcleo"]; })) : "Ninguno destaca.";
	PF.id("ev").innerHTML = j.ev.length ? PF.filas(j.ev.slice().reverse().map(function(x){ return [PF.hora(x[0], 1) + "  " + PF.marca[x[1]][1], x[2]]; })) : "Todavía no hay avisos.";
}
function carga(){ PF.leer("estado.json", pinta, function(){ if(!D) PF.id("pf_msg").textContent = "Todavía no hay datos. La primera lectura tarda un minuto."; }); }
function inicio(){
	show_menu(); document.form.current_page.value = document.form.next_page.value = location.pathname.substring(1);
	carga(); setInterval(carga, 20000);
	PF.id("b_act").onclick = function(){ PF.pedir(this, "panelestado_estado", "estado.json", D ? D.ts : 0, pinta); };
	PF.id("b_inf").onclick = function(){ PF.pedir(this, "panelestado_informe", "informe.json", ahora, function(j){ ahora = j.ts; var t = PF.id("inf"); t.value = j.texto; t.style.display = PF.id("b_cop").style.display = ""; }); };
	PF.id("b_cop").onclick = function(){ var t = PF.id("inf"), b = this; t.focus(); t.select(); t.setSelectionRange(0, t.value.length); b.value = document.execCommand("copy") ? "Copiado" : "Cópialo a mano"; setTimeout(function(){ b.value = "Copiar"; }, 2500); };
}
</script>
</body>
</html>
