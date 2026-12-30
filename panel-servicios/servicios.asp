<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<!-- panelservicios-pagina -->
<head>
<meta http-equiv="X-UA-Compatible" content="IE=Edge"/>
<meta http-equiv="Content-Type" content="text/html; charset=utf-8"/>
<meta http-equiv="Pragma" content="no-cache"/>
<meta http-equiv="Expires" content="-1"/>
<link rel="shortcut icon" href="images/favicon.png"/>
<title>Servicios del router</title>
<link rel="stylesheet" type="text/css" href="index_style.css"/>
<link rel="stylesheet" type="text/css" href="form_style.css"/>
<script type="text/javascript" src="/js/jquery.js"></script>
<script type="text/javascript" src="/state.js"></script>
<script type="text/javascript" src="/general.js"></script>
<script type="text/javascript" src="/popup.js"></script>
<script type="text/javascript" src="/help.js"></script>
<script type="text/javascript" charset="utf-8" src="/user/panelservicios/comun.js?v=0.3.0"></script>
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
<g fill="#7cc4ff">
<g transform="rotate(0 128 128)"><rect x="117" y="24" width="22" height="34" rx="5"/></g>
<g transform="rotate(45 128 128)"><rect x="117" y="24" width="22" height="34" rx="5"/></g>
<g transform="rotate(90 128 128)"><rect x="117" y="24" width="22" height="34" rx="5"/></g>
<g transform="rotate(135 128 128)"><rect x="117" y="24" width="22" height="34" rx="5"/></g>
<g transform="rotate(180 128 128)"><rect x="117" y="24" width="22" height="34" rx="5"/></g>
<g transform="rotate(225 128 128)"><rect x="117" y="24" width="22" height="34" rx="5"/></g>
<g transform="rotate(270 128 128)"><rect x="117" y="24" width="22" height="34" rx="5"/></g>
<g transform="rotate(315 128 128)"><rect x="117" y="24" width="22" height="34" rx="5"/></g>
</g>
<circle cx="128" cy="128" r="62" fill="none" stroke="#7cc4ff" stroke-width="17"/>
<circle cx="128" cy="128" r="46" fill="#242c30"/>
<polyline points="88,128 106,128 115,108 127,152 139,104 150,132 168,128" fill="none" stroke="#5fc98b" stroke-width="9" stroke-linejoin="round" stroke-linecap="round"/>
</svg>
<span><span class="pf-head-t">Servicios del router</span><span class="pf-head-s">DIAZGZA · asus_scripts-rmel &#8599;</span></span>
</a>
<div style="margin:8px 0 10px" class="splitLine"></div>
<div class="pf">
<div class="pf-cab"><div id="c"></div><input type="button" class="button_gen" id="b_act" value="Refrescar"/><input type="button" class="button_gen" id="b_upd" value="Buscar actualización"/></div>
<div id="upd" class="pf-q" style="margin-top:4px"></div>
<div class="pf-g" id="f"></div>
<h3>Anomalías</h3><div id="an"></div>
<h3>Tareas programadas (cron)</h3><div id="cron"></div>
<h3>Watchdogs</h3><div id="watch"></div>
<h3>Addons instalados</h3><div id="addons"></div>
<h3>Puertos en escucha (UI y servicios)</h3><div id="puertos"></div>
<h3>Scripts de evento de Merlin</h3><div id="scripts"></div>
<h3>Procesos clave</h3><div id="proc"></div>
<div id="pf_msg" role="status"></div>
</div>
</td></tr></table></td></tr></table></td>
<td width="10" align="center" valign="top">&nbsp;</td></tr></table>
</form>
<div id="footer"></div>
<script type="text/javascript">
var D = null;
/* Que es cada proceso clave y como suele instalarse (para tooltip + desplegable) */
var PROC = {
	caddy: { d: "Servidor web y proxy inverso con HTTPS automatico. Aqui sirve los paneles y los certificados locales.", inst: "Entware u otro addon (p. ej. LocalCA)." },
	dnsmasq: { d: "Servidor DNS y DHCP del router: resuelve nombres y reparte las IPs de la red local.", inst: "Firmware (parte del sistema, siempre activo)." },
	httpd: { d: "Servidor web de la interfaz de administracion del router (esta misma pagina).", inst: "Firmware (siempre activo)." },
	dropbear: { d: "Servidor SSH ligero del router: permite el acceso por consola (puerto 222).", inst: "Firmware." },
	openvpn: { d: "Cliente o servidor de VPN OpenVPN.", inst: "Firmware (VPN > OpenVPN)." },
	nginx: { d: "Servidor web alternativo; en algunos modelos lo usa parte de la interfaz o un addon.", inst: "Firmware o addon." },
	cloudflared: { d: "Cloudflare Tunnel: publica servicios en Internet a traves de la red de Cloudflare sin abrir puertos ni necesitar IP publica. Si sale como «no instalado», en este router no se usa.", inst: "Se instala a mano desde Entware (opkg) o como binario en /jffs; NO viene con Merlin." },
	tailscaled: { d: "Tailscale: VPN de malla basada en WireGuard para unir tus dispositivos. Si sale «no instalado», aqui no se usa.", inst: "Addon de Entware/amtm; NO viene con Merlin." }
};
function estadoProc(st){ return st === "activo" ? PF.pastilla("activo", "ok") : st === "parado" ? PF.pastilla("parado", "off") : PF.pastilla("no instalado", ""); }
function pintaProc(j){
	var porProg = {};
	j.puertos.forEach(function(x){ (porProg[x[2]] = porProg[x[2]] || []).push(x[0] + "/" + x[1]); });
	return j.proc.map(function(x){
		var info = PROC[x.n] || { d: "Proceso del sistema." };
		var pts = porProg[x.n] ? porProg[x.n].join(", ") : "–";
		var estado = x.st === "activo" ? ("en ejecucion (" + x.cnt + (x.cnt == 1 ? " proceso)" : " procesos)")) : x.st === "parado" ? "instalado pero parado" : "no instalado en este router";
		var det = '<div class="pf-det"><div style="margin-bottom:6px">' + PF.e(info.d) + '</div><table class="pf-t">' +
			'<tr><th>Estado</th><td>' + PF.e(estado) + '</td></tr>' +
			(x.pids ? '<tr><th>PIDs</th><td>' + PF.e(x.pids) + '</td></tr>' : '') +
			(x.bin ? '<tr><th>Ejecutable</th><td>' + PF.e(x.bin) + '</td></tr>' : '') +
			(x.via ? '<tr><th>Origen</th><td>' + PF.e(x.via) + '</td></tr>' : '') +
			'<tr><th>Puertos en escucha</th><td>' + PF.e(pts) + '</td></tr>' +
			(info.inst ? '<tr><th>Como se instala</th><td>' + PF.e(info.inst) + '</td></tr>' : '') +
			'</table></div>';
		return '<details class="pf-dp"><summary><span class="pf-pname" title="' + PF.e(info.d) + '">' + PF.e(x.n) + '</span>' + estadoProc(x.st) + '</summary>' + det + '</details>';
	}).join("");
}
function vac(t){ return '<div class="pf-vacio">' + t + '</div>'; }
function pastEdad(e){ return e === null ? PF.pastilla("sin log", "aviso") : PF.pastilla("hace " + PF.tiempo(e), e > 1800 ? "aviso" : "ok"); }
function pinta(j){
	D = j; var s = j.sys, viejo = Date.now() / 1000 - j.ts > 400;
	PF.id("c").textContent = "Panel Servicios v" + j.v + "  ·  " + j.modelo + "  ·  Merlin " + j.fw + "  ·  encendido " + PF.tiempo(j.up) + "  ·  lectura de las " + PF.hora(j.ts);
	PF.id("pf_msg").textContent = viejo ? "Esta lectura es antigua: la tarea automática (cron cada 2 min) podría no estar funcionando." : "";
	PF.id("f").innerHTML =
		PF.ficha("Scripts JFFS", s.js2 ? "Activados" : "Desactivados", "", "hooks de /jffs/scripts", s.js2 ? "ok" : "critico") +
		PF.ficha("Entware /opt", s.ent ? "Montado" : "No", "", s.opt || "paquetes opcionales", s.ent ? "ok" : "aviso") +
		PF.ficha("Tareas cron", s.ncron, "", "programadas en total") +
		PF.ficha("WireGuard", s.wg ? "Activo" : "—", "", "interfaz de túnel", s.wg ? "ok" : "");
	PF.id("an").innerHTML = PF.avisos(j.an, "Todo correcto: sin anomalías.");
	if(j.an.some(function(a){ return /^wd_/.test(a.id); })){
		PF.id("an").innerHTML += '<div class="pf-rep"><input type="button" class="button_gen" id="b_rep" value="Reparar cron de watchdogs"/> <span class="pf-q">Vuelve a programar en cron (cada 2 min) los watchdogs que lo hayan perdido.</span></div>';
		PF.id("b_rep").onclick = function(){ PF.pedir(this, "panelservicios_reparar", "servicios.json", D ? D.ts : 0, pinta); };
	}
	PF.id("cron").innerHTML = j.cron.length ? PF.tabla(["Programación", "Comando", "Etiqueta"],
		j.cron.map(function(x){ return [x[0], x[1], x[2] ? { html: PF.pastilla(x[2]) } : "–"]; })) : vac("No hay tareas cron.");
	PF.id("watch").innerHTML = j.watch.length ? PF.tabla(["Watchdog", "Cron", "Ejecutable", "Última señal"],
		j.watch.map(function(x){ return [x.n,
			{ html: PF.pastilla(x.cron ? "sí" : "no", x.cron ? "ok" : "off") },
			{ html: PF.pastilla(x.x ? "sí" : "no", x.x ? "ok" : "off") },
			{ html: pastEdad(x.edad) + (x.ult ? '<div class="pf-q">' + PF.e(x.ult) + '</div>' : "") }]; })) : vac("No se han encontrado watchdogs (*watchdog*.sh en /jffs/scripts).");
	PF.id("addons").innerHTML = j.addons.length ? PF.tabla(["Addon", "Versión"],
		j.addons.map(function(x){ return [x[0], { html: PF.pastilla(x[1], "mono") }]; })) : vac("Sin addons en /jffs/addons.");
	PF.id("puertos").innerHTML = j.puertos.length ? PF.tabla(["Proto", "Puerto", "Programa", "Escucha en"],
		j.puertos.map(function(x){ var all = x[3] === "0.0.0.0" || x[3] === "::" || x[3] === "*";
			return [x[0], { html: PF.pastilla(x[1], "mono") }, x[2] || "–", { html: all ? PF.pastilla(x[3] + " (todas)", "aviso") : PF.e(x[3]) }]; })) : vac("Nada en escucha.");
	PF.id("scripts").innerHTML = j.scripts.length ? PF.tabla(["Script", "Ejecutable", "Líneas propias"],
		j.scripts.map(function(x){ return [x[0], { html: PF.pastilla(x[1] ? "sí" : "no", x[1] ? "ok" : "off") }, x[2]]; })) : vac("No hay scripts de evento en /jffs/scripts.");
	PF.id("proc").innerHTML = j.proc.length ? pintaProc(j) : vac("—");
}
function carga(){ PF.leer("servicios.json", pinta, function(){ if(!D) PF.id("pf_msg").textContent = "Todavía no hay datos. La primera lectura tarda un momento."; }); }
var updTs = 0;
function pintaUpd(j){
	updTs = j.ts;
	if(j.hay){
		PF.id("upd").innerHTML = '<b style="color:#f5c04a">Hay una versión nueva: ' + PF.e(j.remoto) + '</b> (tienes ' + PF.e(j.local) + ') &nbsp;' +
			'<input type="button" class="button_gen" id="b_go" value="Actualizar ahora"/>';
		PF.id("b_go").onclick = function(){ this.disabled = true; this.value = "Actualizando…"; PF.orden("panelservicios_actualizar"); PF.id("upd").innerHTML = "Actualizando… recarga la página (Ctrl+F5) en un minuto."; };
	} else if(j.remoto){
		PF.id("upd").innerHTML = "Estás en la última versión (" + PF.e(j.local) + ").";
	} else {
		PF.id("upd").innerHTML = "No se ha podido consultar el repositorio (¿sin internet?).";
	}
}
function inicio(){
	show_menu(); document.form.current_page.value = document.form.next_page.value = location.pathname.substring(1);
	carga(); setInterval(carga, 20000);
	PF.id("b_act").onclick = function(){ PF.pedir(this, "panelservicios_datos", "servicios.json", D ? D.ts : 0, pinta); };
	PF.id("b_upd").onclick = function(){ PF.pedir(this, "panelservicios_buscar", "buscar.json", updTs, pintaUpd); };
}
</script>
</body>
</html>
