<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<!-- panelkasa-pagina -->
<head>
<meta http-equiv="X-UA-Compatible" content="IE=Edge"/>
<meta http-equiv="Content-Type" content="text/html; charset=utf-8"/>
<meta http-equiv="Pragma" content="no-cache"/>
<meta http-equiv="Expires" content="-1"/>
<link rel="shortcut icon" href="images/favicon.png"/>
<title>Kasa y Tapo</title>
<link rel="stylesheet" type="text/css" href="index_style.css"/>
<link rel="stylesheet" type="text/css" href="form_style.css"/>
<script type="text/javascript" src="/js/jquery.js"></script>
<script type="text/javascript" src="/state.js"></script>
<script type="text/javascript" src="/general.js"></script>
<script type="text/javascript" src="/popup.js"></script>
<script type="text/javascript" src="/help.js"></script>
<script type="text/javascript" charset="utf-8" src="/user/panelkasa/comun.js?v=0.10.0"></script>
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
<svg style="flex:none;width:300px;height:62px" width="300" height="62" viewBox="0 0 300 62" aria-label="Kasa + Tapo, for Asuswrt-Merlin, DIAZGZA">
<g transform="translate(2,5)">
<rect width="52" height="52" rx="12" fill="#242c30"/>
<path d="M26 11 L26 28" fill="none" stroke="#5fc98b" stroke-width="6" stroke-linecap="round"/>
<path d="M15 19 A14 14 0 1 0 37 19" fill="none" stroke="#7cc4ff" stroke-width="6" stroke-linecap="round"/>
</g>
<text x="68" y="30" font-family="Arial,Helvetica,sans-serif" font-size="25" font-weight="bold" fill="#ffffff">Kasa <tspan fill="#7cc4ff">+ Tapo</tspan></text>
<text x="69" y="47" font-family="Arial,Helvetica,sans-serif" font-size="12" fill="#8fbde8">enchufes · sensores · consumo &#160;·&#160; for Asuswrt-Merlin</text>
<text x="298" y="60" text-anchor="end" font-family="Arial,Helvetica,sans-serif" font-size="10" fill="#8a9aa2">DIAZGZA &#8599;</text>
</svg>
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
<h3>Enchufes Kasa</h3><div id="tabla"></div>
<div style="margin-top:8px" class="pf-mini">Añadir por IP: <input type="text" id="ipin" size="15" placeholder="192.168.0.50"/> <input type="button" class="button_gen" id="b_add" value="Añadir"/></div>
<h3>Tapo (hub, sensores, enchufes y cámaras)</h3>
<div id="tapocfg" class="pf-q" style="margin-bottom:6px"></div>
<div id="tapo"></div>
<div style="margin-top:8px" class="pf-mini">Añadir Tapo (hub · enchufe · <b>cámara</b>) por IP: <input type="text" id="tipin" size="15" placeholder="192.168.0.217"/> <input type="button" class="button_gen" id="b_tadd" value="Añadir Tapo"/></div>
<div class="pf-mini" style="margin-top:4px;color:#8fbde8">Las <b>cámaras Tapo</b> (C100/C200/C210/C500…) se añaden igual: pon su IP aquí o pulsa «Buscar enchufes» (escanea el puerto 443). El panel detecta el tipo y mostrará sus controles (privacidad/lente, LED, movimiento, PTZ). El vídeo en vivo va por Home Assistant/ONVIF, no por este panel.</div>
<h3>Grabación de cámaras a USB <span class="pf-mini" id="usbinfo"></span></h3>
<div id="grabmsg" class="pf-mini" style="margin-bottom:6px"></div>
<div id="grab"></div>
<div class="pf-q" style="margin-top:8px">
<b>Añadir cámara para grabar</b> <span class="pf-mini">(Foscam, Reolink, Hikvision, Dahua, Tapo, ONVIF/RTSP…)</span>
<input type="button" class="button_gen" id="b_camscan" value="Buscar cámaras en la red" style="margin-left:8px"/>
<div id="cams" class="pf-mini" style="margin:4px 0"></div>
<div class="pf-mini" style="margin-top:4px;line-height:1.9">
Marca <select id="gmarca">
 <option value="onvif">Otra / ONVIF (manual)</option>
 <option value="foscam">Foscam</option>
 <option value="reolink">Reolink</option>
 <option value="hik">Hikvision</option>
 <option value="dahua">Dahua</option>
 <option value="amcrest">Amcrest</option>
 <option value="tapo">Tapo (TP-Link)</option>
</select>
&nbsp;Nombre <input type="text" id="gnom" size="8" placeholder="salon"/>
&nbsp;IP <input type="text" id="gip" size="13" placeholder="192.168.0.60"/>
&nbsp;Puerto <input type="text" id="gport" size="4" value="554"/>
&nbsp;Ruta <input type="text" id="gpath" size="16" placeholder="/videoMain"/><br>
Usuario <input type="text" id="guser" size="8"/>
&nbsp;Clave <input type="password" id="gpass" size="10"/>
&nbsp;Segmento(s) <input type="text" id="gseg" size="4" value="600"/>
&nbsp;Días <input type="text" id="gkeep" size="3" value="7"/><br>
Modo <select id="gmode"><option value="cont">Continua</option><option value="mov">Por movimiento</option></select>
<span id="movcfg" style="display:none">&nbsp;Sensibilidad <select id="gsens"><option value="0.15">Baja</option><option value="0.08" selected="selected">Media</option><option value="0.04">Alta</option></select> <span id="senshelp" title="¿Qué es la sensibilidad?" style="cursor:pointer;color:#5aa9e6;font-weight:bold">&#9432;</span>&nbsp;Clip(s) <input type="text" id="gclip" size="4" value="30"/></span><br>
Sonido <input type="checkbox" id="gaud"/> detectar
<span id="audcfg" style="display:none">&nbsp;Sensibilidad <select id="gasens"><option value="-25">Baja</option><option value="-32" selected="selected">Media</option><option value="-40">Alta</option></select> <span id="audhelp" title="¿Qué es la sensibilidad de sonido?" style="cursor:pointer;color:#5aa9e6;font-weight:bold">&#9432;</span></span>
&nbsp;<input type="button" class="button_gen" id="b_gadd" value="Añadir cámara"/>
<input type="button" class="button_gen" id="b_gcancel" value="Cancelar" style="display:none"/>
<div id="sensinfo" class="pf-mini" style="display:none;margin-top:8px;max-width:680px;border-left:3px solid #5aa9e6;padding:6px 10px;background:rgba(90,169,230,0.08)">
<b>Sensibilidad de la detección de movimiento</b><br>
Indica cuánto debe cambiar la imagen para contar como movimiento (umbral del <i>scene score</i> de ffmpeg, de 0 a 1). Cada 2&nbsp;s el addon compara la escena y, si el cambio supera el umbral, graba un clip de los segundos indicados en «Clip(s)».<br>
• <b>Alta</b> (0.04): detecta cambios pequeños (alguien al fondo, un gato). Más avisos, pero puede dispararse con sombras, lluvia, insectos o cambios de luz.<br>
• <b>Media</b> (0.08): equilibrio recomendado para la mayoría de escenas.<br>
• <b>Baja</b> (0.15): solo cambios grandes (alguien cruzando de cerca). Menos falsos positivos, pero puede pasar por alto movimientos lejanos.<br>
<i>Consejo:</i> si graba de más, baja la sensibilidad; si se le escapan cosas, súbela. Y «Clip(s)» es la duración de cada grabación tras detectar movimiento.
</div>
<div id="audinfo" class="pf-mini" style="display:none;margin-top:8px;max-width:680px;border-left:3px solid #5aa9e6;padding:6px 10px;background:rgba(90,169,230,0.08)">
<b>Detección por sonido</b><br>
Vigila el audio de la cámara y reacciona a los ruidos fuertes. El umbral se mide en decibelios (dB); el ambiente en silencio ronda −50 dB y un ruido claro sube hacia −30 dB.<br>
• <b>Alta</b> (−40 dB): reacciona a sonidos moderados (una conversación, pasos). Más avisos.<br>
• <b>Media</b> (−32 dB): equilibrio recomendado (un golpe, una puerta, un grito).<br>
• <b>Baja</b> (−25 dB): solo ruidos muy fuertes (cristales, alarma). Menos falsos positivos.<br>
En modo <b>Por movimiento</b>, un ruido por encima del umbral <b>también inicia la grabación</b> del clip (detecta por movimiento <i>o</i> por sonido). En modo <b>Continua</b>, cada segmento con un pico de sonido por encima del umbral se <b>anota en el registro</b> («sonido fuerte en …»). Requiere que la cámara tenga micrófono/audio en el RTSP.
</div>
</div>
</div>
<div class="pf-mini" style="margin-top:6px;color:#8fbde8">Graba el RTSP de la cámara al USB del router por segmentos (estilo NVR), con retención automática y reinicio si se cae. Elige la marca (rellena puerto y ruta típicos; puedes editarlos), pon IP y el usuario/clave de la cámara (en Tapo, la «cuenta de dispositivo» de Ajustes → Avanzado). También por SSH: <code>panel-kasa grabcfg salon rtsp://usuario:clave@192.168.0.60:554/stream1 600 7</code>. Los vídeos quedan en el USB (<code>panelkasa-rec/&lt;nombre&gt;/</code>), accesibles por Samba/USB.</div>
<h3>Consumo (W)</h3>
<div class="pf-mini" style="margin-bottom:4px">Enchufe: <select id="selg"></select></div>
<div id="g"><div class="pf-vacio">Sin datos de consumo todavía.</div></div>
<h3>Coste</h3>
<div class="pf-mini">Precio: <input type="number" id="eurin" step="0.001" min="0" size="6" style="width:80px"/> €/kWh <input type="button" class="button_gen" id="b_eur" value="Guardar"/></div>
<h3>Programaciones</h3><div id="prog"></div>
<div style="margin-top:8px" class="pf-mini">Enchufe <select id="pgdev"></select> a las <input type="time" id="pgh" value="23:00"/> <select id="pgacc"><option value="off">Apagar</option><option value="on">Encender</option></select> <input type="button" class="button_gen" id="b_prog" value="Añadir horario"/></div>
<h3>Watchdog (reinicia si un host no responde)</h3><div id="wd"></div>
<div style="margin-top:8px" class="pf-mini">Enchufe <select id="wddev"></select> vigila el host <input type="text" id="wdhost" size="15" placeholder="192.168.0.1"/> <input type="button" class="button_gen" id="b_wd" value="Añadir watchdog"/></div>
<h3>Registro y avisos <input type="button" class="button_gen" id="b_logclr" value="Limpiar" style="float:right"/><input type="button" class="button_gen" id="b_logpdf" value="Descargar PDF" style="float:right;margin-right:6px"/></h3>
<div id="avisos"></div>
<div id="logs"></div>
<div class="pf-mini" style="margin-top:4px;color:#8fbde8">Avisos en vivo (config y estado) y últimos eventos del addon: descubrimientos, encendidos/apagados, grabaciones, fallos de credenciales o de dispositivos (hub, enchufes, cámaras). También en el syslog del router (<code>logger -t panelkasa</code>) y por SSH con <code>panel-kasa verlog</code>.</div>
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
function catTapo(c){
	c = String(c || "");
	if(/temp.*hmdt|temp.*humid|humid/.test(c)) return "Temperatura y humedad";
	if(/motion/.test(c)) return "Movimiento";
	if(/contact/.test(c)) return "Puerta / ventana";
	if(/water|leak/.test(c)) return "Fuga de agua";
	if(/button/.test(c)) return "Botón";
	if(/smoke/.test(c)) return "Humo";
	if(/plug|switch/.test(c)) return "Enchufe";
	return c || "Sensor";
}
function lecturaTapo(h){
	var p = [];
	if(h.temp !== null && h.temp !== undefined) p.push(PF.n(h.temp, 1) + " °C");
	if(h.hum !== null && h.hum !== undefined) p.push(PF.n(h.hum, 0) + " % HR");
	return p.length ? p.join("  ·  ") : "–";
}
function pintaTapo(j){
	var t = j.tapo || [];
	PF.id("tapocfg").innerHTML = j.tcfg ? "" : '<b style="color:#f5c04a">Faltan las credenciales Tapo.</b> Ponlas en el router: menú del addon, opción «Credenciales Tapo» (usuario admin + la clave de tu cuenta Tapo).';
	if(!t.length){ PF.id("tapo").innerHTML = vac("No hay dispositivos Tapo. Pulsa «Buscar enchufes» o añade una IP abajo: vale el hub H200, un enchufe o una cámara Tapo."); return; }
	PF.id("tapo").innerHTML = t.map(function(d){
		if(!d.online)
			return '<div class="pf-a aviso"><b class="pf-m">!</b><div><b>' + PF.e(d.alias) + '</b> <span class="pf-mini">' + PF.e(d.ip) + '</span><br>' + PF.e(d.err || "sin respuesta") + ' &nbsp;' + btn("tdel", d.i, "Quitar") + '</div></div>';
		var head = '<div class="pf-cab" style="margin-top:12px"><div><b>' + PF.e(d.alias) + '</b> <span class="pf-mini">' + PF.e(d.modelo || "") + ' · ' + PF.e(d.ip) + '</span></div>';
		if(d.hub){
			head += PF.pastilla((d.hijos ? d.hijos.length : 0) + " sensor(es)", "");
		} else if(d.cam){
			head += (d.priv === "on" ? btn("tprivoff", d.i, "Mostrar vídeo") : btn("tprivon", d.i, "Tapar lente"));
			head += (d.led === "on" ? btn("tledoff", d.i, "LED off") : btn("tledon", d.i, "LED on"));
			head += (d.md === "on" ? btn("tmdoff", d.i, "Mov. off") : btn("tmdon", d.i, "Mov. on"));
		} else {
			head += (d.on === 1 ? btn("toff", d.i, "Apagar") : d.on === 0 ? btn("ton", d.i, "Encender") : PF.pastilla("—", ""));
		}
		head += btn("tdel", d.i, "Quitar") + '</div>';
		var body = "";
		if(d.hub && d.hijos && d.hijos.length){
			body = PF.tabla(["Sensor", "Tipo", "Estado", "Lectura", "Batería"], d.hijos.map(function(h){
				var est = PF.pastilla(h.st === "online" ? "en línea" : "fuera", h.st === "online" ? "ok" : "off");
				var bat = (h.bat === null || h.bat === undefined) ? "–" : PF.n(h.bat, 0) + " %";
				var batcell = h.low ? { html: PF.pastilla(bat + " baja", "aviso") } : bat;
				return [PF.e(h.n), catTapo(h.cat), { html: est }, lecturaTapo(h), batcell];
			}));
		} else if(d.hub){ body = vac("El hub no reporta sensores todavía."); }
		else if(d.cam){
			var onoff = function(v){ return v === "on" ? "activado" : v === "off" ? "desactivado" : "–"; };
			body = PF.filas([
				["Privacidad (tapar lente)", d.priv === "on" ? "tapada" : d.priv === "off" ? "abierta" : "–"],
				["LED", onoff(d.led)],
				["Detección de movimiento", onoff(d.md)]
			]);
			body += '<div class="pf-mini" style="margin-top:6px">Mover (PTZ): ' + btn("tpl", d.i, "◀") + " " + btn("tpu", d.i, "▲") + " " + btn("tpd", d.i, "▼") + " " + btn("tpr", d.i, "▶") + ' &nbsp;<span class="pf-mini">solo cámaras motorizadas</span></div>';
			body += '<div class="pf-mini" style="margin-top:4px">El vídeo en vivo (RTSP/ONVIF) no se ve en este panel; para verlo usa Home Assistant o un visor.</div>';
		}
		return head + body;
	}).join("");
	wireAcc();
}
function pintaGrab(j){
	var g = j.grab || [];
	PF.id("usbinfo").textContent = (j.usbfree === null || j.usbfree === undefined) ? "" : "USB libre: " + PF.n(j.usbfree, 1) + " GB";
	PF.id("grabmsg").innerHTML = j.ffmpeg ? "" : '<b style="color:#f5c04a">Falta ffmpeg</b> (necesario para grabar vídeo). <input type="button" class="button_gen" id="b_ffmpeg" value="Instalar ffmpeg"/> <span class="pf-mini">(se descarga de Entware, tarda un poco)</span>';
	if(!g.length){
		PF.id("grab").innerHTML = vac("No hay cámaras configuradas para grabar. Añade una por SSH con «panel-kasa grabcfg …» (ver instrucciones abajo).");
	} else {
		PF.id("grab").innerHTML = PF.tabla(["Cámara", "Fuente (RTSP)", "Estado", "Segmentos", "Tamaño", "Último", "Acciones"], g.map(function(r){
			var est;
			if(r.run) est = PF.pastilla("grabando", "ok");
			else if(r.on && r.err) est = PF.pastilla("error", "off") + '<div class="pf-mini" style="color:#ff7b72;max-width:200px">' + PF.e(r.err) + '</div>';
			else if(r.on) est = PF.pastilla("arrancando…", "aviso");
			else est = PF.pastilla("parada", "off");
			var modo = r.mode === "mov" ? ' <span class="pf-p" style="background:#3a6ea5">movimiento</span>' : '';
			if(r.aud == 1) modo += ' <span class="pf-p" style="background:#5a3a8a">sonido</span>';
			var acc = '<button type="button" class="pf-sw" onclick="editarGrab(' + r.i + ')">Editar</button>' + (r.on ? btn("graboff", r.i, "Parar") : btn("grabon", r.i, "Iniciar")) + btn("grabdel", r.i, "Quitar");
			return [{ html: PF.e(r.tag) + modo }, { html: '<span class="pf-mini">' + PF.e(r.url) + '</span>' }, { html: est }, PF.n(r.nseg, 0), PF.n(r.gb, 2) + " GB", r.ultimo ? PF.e(r.ultimo) : "–", { html: acc }];
		}));
	}
	var bf = PF.id("b_ffmpeg");
	if(bf) bf.onclick = function(){ this.disabled = true; this.value = "Instalando…"; PF.pedir(this, "panelkasa_grabffmpeg", "kasa.json", D ? D.ts : 0, pinta, 120); };
	var cs = j.cams || [];
	PF.id("cams").innerHTML = cs.length ? ('<b>Cámaras encontradas</b> (pulsa una para rellenar el formulario):<br>' + cs.map(function(c){
		var br = RTSP[c.brand] ? c.brand : "onvif";
		var tit = (c.server ? "Server: " + c.server + " · " : "") + "ruta " + (c.path || "?");
		return '<button type="button" class="pf-sw" style="background:#3a6ea5;margin:2px 0" title="' + PF.e(tit) + '" onclick="usarCam(\'' + br + '\',\'' + c.ip + '\',\'' + (c.path || "") + '\')">' + PF.e(c.ip) + ' · ' + PF.e(c.brand) + (c.name ? " (" + PF.e(c.name) + ")" : "") + ' · ' + PF.e(c.path || "") + '</button>';
	}).join(" ")) : '<span class="pf-mini">Pulsa «Buscar cámaras en la red» para detectar cámaras por RTSP (Foscam, Hikvision, Reolink, Dahua, Tapo, ONVIF…).</span>';
}
function nivelCls(l){ return l === "e" ? "critico" : l === "w" ? "aviso" : "ok"; }
function pintaLog(j){
	var av = j.avisos || [];
	PF.id("avisos").innerHTML = av.length ? av.map(function(a){
		return '<div class="pf-a ' + nivelCls(a.l) + '"><b class="pf-m">' + (a.l === "e" ? "✕" : a.l === "w" ? "!" : "i") + '</b><div>' + PF.e(a.m) + '</div></div>';
	}).join("") : '<div class="pf-mini" style="color:#5fc98b">Sin avisos: configuración y dispositivos correctos.</div>';
	var lg = j.logs || [];
	PF.id("logs").innerHTML = lg.length ? PF.tabla(["Hora", "Nivel", "Evento"], lg.map(function(e){
		var p = e.l === "e" ? PF.pastilla("error", "off") : e.l === "w" ? PF.pastilla("aviso", "aviso") : PF.pastilla("info", "");
		return [PF.hora(e.t), { html: p }, PF.e(e.m)];
	})) : vac("Sin eventos en el registro todavía.");
}
function pinta(j){
	D = j; var s = j.disp, on = 0, wtot = 0, etot = 0, nem = 0;
	s.forEach(function(d){ if(d.on) on++; if(d.w !== null && d.w !== undefined) wtot += d.w; if(d.eur_dia !== null && d.eur_dia !== undefined) etot += d.eur_dia; if(d.em) nem++; });
	var ntapo = (j.tapo || []).length;
	PF.id("c").textContent = "Panel Kasa v" + j.v + "  ·  " + s.length + " Kasa" + (ntapo ? "  ·  " + ntapo + " Tapo" : "") + "  ·  lectura de las " + PF.hora(j.ts);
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
	pintaTapo(j);
	pintaGrab(j);
	pintaLog(j);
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
var RTSP = {
	onvif:   ["554", ""],
	foscam:  ["554", "/videoMain"],
	reolink: ["554", "/h264Preview_01_main"],
	hik:     ["554", "/Streaming/Channels/101"],
	dahua:   ["554", "/cam/realmonitor?channel=1&subtype=0"],
	amcrest: ["554", "/cam/realmonitor?channel=1&subtype=0"],
	tapo:    ["554", "/stream1"]
};
function b64url(s){ return btoa(unescape(encodeURIComponent(s))).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, ""); }
function verRemota(cb){
	var x = new XMLHttpRequest();
	x.open("GET", "https://raw.githubusercontent.com/DIAZGZA/asus_scripts-rmel/main/panel-kasa/panel-kasa.sh?_=" + Date.now());
	x.onload = function(){ var m = /^VERSION="([^"]+)"/m.exec(x.responseText || ""); cb(m ? m[1] : null); };
	x.onerror = function(){ cb(null); };
	x.send();
}
function verNueva(local, remota){ var a = String(local || "0").split("."), b = String(remota || "0").split("."); for(var i = 0; i < 3; i++){ var x = +a[i] || 0, y = +b[i] || 0; if(y > x) return true; if(y < x) return false; } return false; }
function usarCam(brand, ip, path){
	var m = RTSP[brand] || RTSP.onvif;
	PF.id("gmarca").value = RTSP[brand] ? brand : "onvif";
	PF.id("gip").value = ip; PF.id("gport").value = m[0]; PF.id("gpath").value = (path && path !== "/") ? path : m[1];
	if(!PF.id("gnom").value) PF.id("gnom").value = (brand === "onvif" ? "cam" : brand) + ip.split(".").pop();
	PF.id("guser").focus();
	PF.id("pf_msg").textContent = "Cámara " + ip + " cargada: pon usuario y clave y pulsa «Añadir cámara».";
}
function editarGrab(i){
	var r = ((D && D.grab) || []).filter(function(x){ return x.i === i; })[0]; if(!r) return;
	var m = /^rtsp:\/\/([^:\/]+)(?::(\d+))?(\/.*)?$/.exec(r.url || "");
	PF.id("gmarca").value = "onvif";
	PF.id("gnom").value = r.tag;
	PF.id("gip").value = m ? m[1] : ""; PF.id("gport").value = (m && m[2]) ? m[2] : "554"; PF.id("gpath").value = (m && m[3]) ? m[3] : "";
	PF.id("guser").value = ""; PF.id("gpass").value = "";
	PF.id("gseg").value = r.seg; PF.id("gkeep").value = r.keep;
	PF.id("gmode").value = r.mode || "cont"; PF.id("movcfg").style.display = (r.mode === "mov") ? "inline" : "none";
	if(r.sens) PF.id("gsens").value = r.sens; if(r.clip) PF.id("gclip").value = r.clip;
	PF.id("gaud").checked = (r.aud == 1); PF.id("audcfg").style.display = (r.aud == 1) ? "inline" : "none";
	if(r.asens) PF.id("gasens").value = r.asens;
	PF.id("gnom").readOnly = true; PF.id("gnom").style.background = "#2a2a2a";
	PF.id("b_gadd").value = "Guardar cambios";
	PF.id("b_gcancel").style.display = "inline";
	PF.id("pf_msg").textContent = "Editando «" + r.tag + "»: cambia lo que quieras y pulsa «Guardar cambios». Deja usuario y clave en blanco para conservar los actuales.";
	PF.id("gnom").scrollIntoView();
}
function cancelarEdicion(){
	PF.id("gnom").readOnly = false; PF.id("gnom").style.background = "";
	PF.id("gnom").value = ""; PF.id("gip").value = ""; PF.id("gpath").value = ""; PF.id("guser").value = ""; PF.id("gpass").value = "";
	PF.id("gaud").checked = false; PF.id("audcfg").style.display = "none"; PF.id("audinfo").style.display = "none";
	PF.id("b_gadd").value = "Añadir cámara";
	PF.id("b_gcancel").style.display = "none";
	PF.id("pf_msg").textContent = "Edición cancelada.";
}
function logPDF(){
	var av = (D && D.avisos) || [], lg = (D && D.logs) || [];
	var h = '<html><head><meta charset="utf-8"><title>Registro Panel Kasa</title><style>body{font:12px Arial,Helvetica,sans-serif;margin:24px;color:#111}h1{font-size:18px;margin:0 0 4px}h2{font-size:14px;margin:18px 0 6px}table{border-collapse:collapse;width:100%}td,th{border:1px solid #ccc;padding:4px 6px;text-align:left;font-size:11px}.e{color:#b00020}.w{color:#9a6a00}</style></head><body>';
	h += '<h1>Panel Kasa — Registro y avisos</h1><div>Generado: ' + new Date().toLocaleString() + '</div>';
	h += '<h2>Avisos</h2>';
	h += av.length ? ('<ul>' + av.map(function(a){ return '<li class="' + (a.l === "e" ? "e" : a.l === "w" ? "w" : "") + '">' + PF.e(a.m) + '</li>'; }).join("") + '</ul>') : '<div>Sin avisos.</div>';
	h += '<h2>Eventos</h2><table><tr><th>Hora</th><th>Nivel</th><th>Evento</th></tr>';
	h += lg.map(function(e){ var d = new Date(e.t * 1000); return '<tr><td>' + d.toLocaleString() + '</td><td class="' + (e.l === "e" ? "e" : e.l === "w" ? "w" : "") + '">' + (e.l === "e" ? "ERROR" : e.l === "w" ? "AVISO" : "info") + '</td><td>' + PF.e(e.m) + '</td></tr>'; }).join("");
	h += '</table></body></html>';
	var w = window.open("", "_blank");
	if(!w){ PF.id("pf_msg").textContent = "Permite las ventanas emergentes para generar el PDF."; return; }
	w.document.write(h); w.document.close(); w.focus(); setTimeout(function(){ w.print(); }, 400);
}
function inicio(){
	show_menu(); document.form.current_page.value = document.form.next_page.value = location.pathname.substring(1);
	carga(); setInterval(carga, 20000);
	PF.id("b_act").onclick = function(){ PF.pedir(this, "panelkasa_datos", "kasa.json", D ? D.ts : 0, pinta); };
	PF.id("b_disc").onclick = function(){ PF.pedir(this, "panelkasa_discover", "kasa.json", D ? D.ts : 0, pinta, 120); };
	PF.id("b_upd").onclick = function(){
		var btn = this, txt = btn.value; btn.disabled = true; btn.value = "Un momento…";
		verRemota(function(rv){
			btn.disabled = false; btn.value = txt;
			var lv = D ? D.v : null;
			if(!rv){ PF.id("upd").innerHTML = "No se ha podido consultar GitHub (¿sin internet?)."; return; }
			if(verNueva(lv, rv)){
				PF.id("upd").innerHTML = '<b style="color:#f5c04a">Hay una versión nueva: ' + PF.e(rv) + '</b> (tienes ' + PF.e(lv) + ') &nbsp;<input type="button" class="button_gen" id="b_go" value="Actualizar ahora"/>';
				PF.id("b_go").onclick = function(){ this.disabled = true; this.value = "Actualizando…"; PF.orden("panelkasa_actualizar"); PF.id("upd").innerHTML = "Actualizando… recarga la página (Ctrl+F5) en un minuto."; };
			} else { PF.id("upd").innerHTML = "Estás en la última versión (" + PF.e(lv) + ")."; }
		});
	};
	PF.id("selg").onchange = pintaGrafica;
	PF.id("b_add").onclick = function(){ var ip = PF.id("ipin").value.replace(/\s/g, ""); if(!esIP(ip)){ PF.id("pf_msg").textContent = "IP no válida."; return; } PF.pedir(this, "panelkasa_add_" + ipev(ip), "kasa.json", D ? D.ts : 0, pinta, 20); };
	PF.id("b_tadd").onclick = function(){ var ip = PF.id("tipin").value.replace(/\s/g, ""); if(!esIP(ip)){ PF.id("pf_msg").textContent = "IP no válida."; return; } PF.pedir(this, "panelkasa_tadd_" + ipev(ip), "kasa.json", D ? D.ts : 0, pinta, 25); };
	PF.id("b_eur").onclick = function(){ var v = PF.id("eurin").value.replace(",", "."); if(!/^\d*\.?\d+$/.test(v)){ PF.id("pf_msg").textContent = "Precio no válido."; return; } PF.pedir(this, "panelkasa_eur_" + v.replace(".", "_"), "kasa.json", D ? D.ts : 0, pinta); };
	PF.id("b_prog").onclick = function(){ var i = PF.id("pgdev").value, h = PF.id("pgh").value.replace(":", ""), a = PF.id("pgacc").value; if(i === "" || !/^\d{4}$/.test(h)){ PF.id("pf_msg").textContent = "Elige enchufe y hora."; return; } PF.pedir(this, "panelkasa_prog_" + i + "_" + h + "_" + a, "kasa.json", D ? D.ts : 0, pinta); };
	PF.id("b_wd").onclick = function(){ var i = PF.id("wddev").value, host = PF.id("wdhost").value.replace(/\s/g, ""); if(i === "" || !esIP(host)){ PF.id("pf_msg").textContent = "Elige enchufe y host válido."; return; } PF.pedir(this, "panelkasa_wd_" + i + "_" + ipev(host), "kasa.json", D ? D.ts : 0, pinta); };
	PF.id("b_logclr").onclick = function(){ PF.pedir(this, "panelkasa_loglimpiar", "kasa.json", D ? D.ts : 0, pinta); };
	PF.id("b_logpdf").onclick = logPDF;
	PF.id("b_camscan").onclick = function(){ PF.id("pf_msg").textContent = "Buscando cámaras por RTSP en la red… (puede tardar un minuto)"; PF.pedir(this, "panelkasa_buscarcam", "kasa.json", D ? D.ts : 0, pinta, 150); };
	PF.id("gmarca").onchange = function(){ var m = RTSP[this.value]; if(m){ PF.id("gport").value = m[0]; PF.id("gpath").value = m[1]; } };
	PF.id("b_gadd").onclick = function(){
		var nm = PF.id("gnom").value.replace(/[^A-Za-z0-9_.-]/g, ""), ip = PF.id("gip").value.replace(/\s/g, "");
		if(!nm || !esIP(ip)){ PF.id("pf_msg").textContent = "Pon un nombre y una IP válida de la cámara."; return; }
		var port = PF.id("gport").value.replace(/\D/g, "") || "554";
		var path = PF.id("gpath").value.trim(); if(path && path.charAt(0) !== "/") path = "/" + path;
		var u = encodeURIComponent(PF.id("guser").value), p = encodeURIComponent(PF.id("gpass").value);
		var cred = u ? (u + (p ? ":" + p : "") + "@") : "";
		var url = "rtsp://" + cred + ip + ":" + port + path;
		var seg = PF.id("gseg").value.replace(/\D/g, "") || "600", keep = PF.id("gkeep").value.replace(/\D/g, "") || "7";
		var mode = PF.id("gmode").value, sens = PF.id("gsens").value, clip = PF.id("gclip").value.replace(/\D/g, "") || "30";
		var aud = PF.id("gaud").checked ? "1" : "0", asens = PF.id("gasens").value;
		var editando = PF.id("gnom").readOnly;
		PF.id("pf_msg").textContent = (editando ? "Guardando cambios en «" : "Añadiendo «") + nm + "»…";
		PF.pedir(this, "panelkasa_grabadd_" + b64url(nm + "|" + url + "|" + seg + "|" + keep + "|" + mode + "|" + sens + "|" + clip + "|" + aud + "|" + asens), "kasa.json", D ? D.ts : 0, pinta, 20);
		var reset = function(){ PF.id("gnom").readOnly = false; PF.id("gnom").style.background = ""; PF.id("b_gadd").value = "Añadir cámara"; PF.id("b_gcancel").style.display = "none"; };
		reset(); setTimeout(reset, 2000);
		PF.id("gnom").value = ""; PF.id("guser").value = ""; PF.id("gpass").value = "";
		PF.id("gaud").checked = false; PF.id("audcfg").style.display = "none"; PF.id("audinfo").style.display = "none"; PF.id("sensinfo").style.display = "none";
	};
	PF.id("b_gcancel").onclick = cancelarEdicion;
	PF.id("senshelp").onclick = function(){ var s = PF.id("sensinfo"); s.style.display = s.style.display === "none" ? "block" : "none"; };
	PF.id("audhelp").onclick = function(){ var s = PF.id("audinfo"); s.style.display = s.style.display === "none" ? "block" : "none"; };
	PF.id("gaud").onchange = function(){ PF.id("audcfg").style.display = this.checked ? "inline" : "none"; if(!this.checked) PF.id("audinfo").style.display = "none"; };
	PF.id("gmode").onchange = function(){ var mov = this.value === "mov"; PF.id("movcfg").style.display = mov ? "inline" : "none"; if(!mov) PF.id("sensinfo").style.display = "none"; };
}
</script>
</body>
</html>
