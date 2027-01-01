<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<!-- aimeshrmel-pagina -->
<head>
<meta http-equiv="X-UA-Compatible" content="IE=Edge"/>
<meta http-equiv="Content-Type" content="text/html; charset=utf-8"/>
<meta http-equiv="Pragma" content="no-cache"/>
<meta http-equiv="Expires" content="-1"/>
<link rel="shortcut icon" href="images/favicon.png"/>
<title>Nodos AiMesh</title>
<link rel="stylesheet" type="text/css" href="index_style.css"/>
<link rel="stylesheet" type="text/css" href="form_style.css"/>
<script type="text/javascript" src="/js/jquery.js"></script>
<script type="text/javascript" src="/state.js"></script>
<script type="text/javascript" src="/general.js"></script>
<script type="text/javascript" src="/popup.js"></script>
<script type="text/javascript" src="/help.js"></script>
<script type="text/javascript" charset="utf-8" src="/user/aimeshrmel/comun.js?v=0.1.6"></script>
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
<table width="780px" border="0" cellpadding="5" cellspacing="0" bordercolor="#6b8fa3" class="FormTitle" id="FormTitle"><tr><td bgcolor="#4D595D" valign="top">
<a class="pf-head" style="margin-top:8px" href="https://github.com/DIAZGZA/asus_scripts-rmel" target="_blank" rel="noopener" title="Abrir el repositorio en GitHub (DIAZGZA/asus_scripts-rmel)">
<svg width="48" height="48" viewBox="0 0 256 256" aria-hidden="true">
<line x1="128" y1="128" x2="128" y2="46" stroke="#5fc98b" stroke-width="7"/>
<line x1="128" y1="128" x2="58" y2="196" stroke="#5fc98b" stroke-width="7"/>
<line x1="128" y1="128" x2="198" y2="196" stroke="#5fc98b" stroke-width="7"/>
<circle cx="128" cy="128" r="30" fill="#242c30" stroke="#7cc4ff" stroke-width="9"/>
<circle cx="128" cy="40" r="20" fill="#7cc4ff"/>
<circle cx="52" cy="200" r="20" fill="#7cc4ff"/>
<circle cx="204" cy="200" r="20" fill="#7cc4ff"/>
</svg>
<span><span class="pf-head-t">Nodos AiMesh</span><span class="pf-head-s">DIAZGZA · asus_scripts-rmel &#8599;</span></span>
</a>
<div style="margin:8px 0 10px" class="splitLine"></div>
<div class="pf">
<div class="pf-cab"><div id="c"></div>
<input type="button" class="button_gen" id="b_act" value="Refrescar"/>
<input type="button" class="button_gen" id="b_upd" value="Buscar actualización"/>
<input type="button" class="button_gen" id="b_pdf" value="Informe PDF"/></div>
<div id="upd" class="pf-q" style="margin-top:4px"></div>
<div id="cab2" class="pf-q" style="margin-top:6px"></div>
<div id="avcreds"></div>
<div id="destino"></div>
<div id="nodos"></div>
<div id="pf_msg" role="status"></div>
</div>
</td></tr></table></td></tr></table></td>
<td width="10" align="center" valign="top">&nbsp;</td></tr></table>
</form>
<div id="footer"></div>
<script type="text/javascript">
var D = null, updTs = 0, accTs = 0;
function vac(t){ return '<div class="pf-vacio">' + t + '</div>'; }
function band(b){ return '<span class="pf-band">' + PF.e(b) + '</span>'; }

/* tabla de puertos Ethernet del nodo */
function pintaPuertos(ports){
	var fis = ports.filter(function(p){ return p.wifi === 0; });
	if(!fis.length) return vac("Sin puertos Ethernet.");
	return PF.tabla([
			PF.th("Puerto", "Interfaz física del nodo (ethX). eth0 suele ser la WAN; el resto, puertos LAN."),
			PF.th("Estado", "Si el puerto tiene enlace activo (up) o no (down)."),
			PF.th("Velocidad", "Velocidad negociada del enlace físico. 1000 Mb/s = Gigabit; 100 o menos indica cable/puerto limitado."),
			PF.th("RX paq.", "Paquetes recibidos por el puerto desde que arrancó el nodo."),
			PF.th("TX paq.", "Paquetes enviados por el puerto desde que arrancó el nodo."),
			PF.th("Errores", "Paquetes con error al recibir o enviar. Si este número sube, revisa el cable o el puerto."),
			PF.th("Colisiones", "Colisiones detectadas en el puerto. En Gigabit full-dúplex debería ser 0.")],
		fis.map(function(p){
			var up = p.op === "up";
			return [p["if"],
				{ html: PF.pastilla(p.op, up ? "ok" : "off") },
				{ html: up ? PF.pastilla(p.sp + " Mb/s", p.sp >= 1000 ? "ok" : "aviso") : "–" },
				PF.grande(p.rxp), PF.grande(p.txp),
				{ html: (p.rxe + p.txe) > 0 ? PF.pastilla(p.rxe + p.txe, "aviso") : "0" },
				{ html: p.col > 0 ? PF.pastilla(p.col, "aviso") : "0" }];
		}));
}
/* clientes WiFi (con backhaul separado) */
function pintaWifi(wifi, caps, soloBackhaul){
	var rows = wifi.filter(function(w){ return soloBackhaul === (caps.indexOf(w.mac.toLowerCase()) >= 0); });
	if(!rows.length) return null;
	return PF.tabla([
			PF.th("Equipo", "Dispositivo conectado por WiFi a este nodo: su IP y, debajo, su dirección MAC."),
			PF.th("Banda", "Banda WiFi por la que está asociado: 2,4 GHz (más alcance) o 5/6 GHz (más velocidad)."),
			PF.th("Enlace ↓/↑", "Velocidad del último paquete recibido (↓) y enviado (↑). Es la tasa física del enlace WiFi, no el tráfico real de datos."),
			PF.th("RSSI", "Nivel de señal recibida del dispositivo (dBm). Cuanto más cerca de 0, mejor: −50 excelente, −70 justo, por debajo de −80 malo."),
			PF.th("Conectado", "Tiempo que el dispositivo lleva asociado de forma continua a este nodo."),
			PF.th("RX paq./bytes", "Datos recibidos DEL dispositivo (paquetes y bytes) desde que se asoció."),
			PF.th("TX paq./bytes", "Datos enviados AL dispositivo (paquetes y bytes) desde que se asoció."),
			PF.th("Reint.", "Reintentos de transmisión WiFi hacia el dispositivo. Muchos reintentos indican interferencias o señal débil.")],
		rows.map(function(w){
			return [{ html: PF.e(w.ip || w.mac) + (w.ip ? '<div class="pf-q">' + PF.e(w.mac) + '</div>' : '') },
				{ html: band(w.band) },
				PF.rate(w.rrx) + " / " + PF.rate(w.rtx),
				{ html: PF.pastilla(w.rssi + " dBm", PF.rssiCls(w.rssi)) },
				PF.tiempo(w.t),
				PF.grande(w.rxp) + " / " + PF.bytes(w.rxb),
				PF.grande(w.txp) + " / " + PF.bytes(w.txb),
				{ html: w.retry > 0 ? PF.pastilla(w.retry, "aviso") : "0" }];
		}));
}
/* clientes cableados (presencia + puerto) */
function pintaWired(wired){
	if(!wired.length) return null;
	return PF.tabla([
			PF.th("Equipo", "Dispositivo cableado detectado tras este nodo (su IP, si se conoce)."),
			PF.th("MAC", "Dirección física (MAC) del dispositivo cableado."),
			PF.th("Puerto", "Puerto del nodo por el que se ve al dispositivo (número de la tabla de direcciones del switch).")],
		wired.map(function(w){ return [w.ip || "–", { html: PF.pastilla(w.mac, "mono") }, { html: PF.pastilla(w.port, "mono") }]; }));
}
function pintaUsb(usb, svc, ent){
	var h = "";
	h += usb.length ? PF.tabla([
			PF.th("Dispositivo", "Partición del almacenamiento USB conectado al nodo (p. ej. /dev/sda1)."),
			PF.th("Montaje", "Ruta del nodo donde está montada la partición."),
			PF.th("Formato", "Sistema de ficheros de la partición (ext2/3/4, NTFS, FAT, exFAT…)."),
			PF.th("Tamaño", "Capacidad total de la partición."),
			PF.th("Usado", "Espacio ocupado y porcentaje de uso de la partición.")],
		usb.map(function(u){ return [{ html: PF.pastilla(u.dev, "mono") }, u.mp, u.fs, u.size, u.used + " (" + u.pct + ")"]; })) : vac("Sin almacenamiento USB montado.");
	h += '<div class="pf-q" style="margin-top:6px">Entware /opt: ' + (ent ? "sí" : "no") +
		' · Servicios activos: ' + (svc && svc.length ? svc.map(PF.e).join(", ") : "–") + '</div>';
	return h;
}

/* una tarjeta de nodo */
function pintaNodo(nd, caps, fwlist){
	var ipu = nd.ip.replace(/\./g, "_");
	var h = '<div class="pf-nodo' + (nd.fuera ? " fuera" : nd.online ? "" : " off") + '">';
	var d = nd.d;
	h += '<div class="pf-nh">';
	if(nd.online){
		h += '<b>' + PF.e(d.model) + '</b>' + (nd.fuera ? PF.pastilla("fuera de la malla", "aviso") : PF.pastilla("online", "ok")) +
			'<span class="pf-q">' + PF.e(nd.ip) + ' · FW ' + PF.e(d.fw) + ' · encendido ' + PF.tiempo(d.up) +
			(d.temp ? ' · ' + d.temp + '°C' : '') + '</span>';
	} else {
		h += '<b>' + PF.e(nd.ip) + '</b>' + PF.pastilla("offline / sin acceso", "off");
	}
	h += '<span class="pf-acc">' +
		'<input type="button" class="button_gen" value="Reiniciar" onclick="accReboot(\'' + ipu + '\',\'' + PF.e(nd.ip) + '\')"/>' +
		'<input type="button" class="button_gen" value="Re-onboard" onclick="accReonboard(\'' + ipu + '\',\'' + PF.e(nd.ip) + '\')"/>' +
		'<input type="button" class="button_gen" value="Backup" onclick="accBackup(\'' + ipu + '\',\'' + PF.e(nd.ip) + '\')"/>' +
		'</span></div>';

	if(nd.fuera){ h += '<div class="pf-a aviso" style="margin:2px 0 8px"><b class="pf-m" title="Aviso">!</b><div><b>Este nodo está accesible pero se ha salido de la malla AiMesh.</b><br>Sigue respondiendo por SSH, pero el router ya no lo reconoce como nodo (normalmente por caída del backhaul). Pulsa <b>Re-onboard</b> para reintegrarlo a la malla.</div></div>'; }

	if(!nd.online){ h += '<div class="pf-q">El nodo no responde por SSH. Comprueba que está encendido, enlazado y que las credenciales son correctas.</div></div>'; return h; }

	/* backhaul */
	var bh = d.wifi.filter(function(w){ return caps.indexOf(w.mac.toLowerCase()) >= 0; });
	var bhtxt = "cableado / desconocido";
	if(bh.length){ bh.sort(function(a, b){ return b.rrx - a.rrx; }); var b = bh[0]; bhtxt = "WiFi " + b.band + " · " + b.rssi + " dBm · " + PF.rate(b.rrx) + " ↓ / " + PF.rate(b.rtx) + " ↑"; }
	else if(d.uplink){ bhtxt = "cable (" + PF.e(d.uplink) + ")"; }
	h += '<div class="pf-q" style="margin-bottom:6px">Backhaul (enlace con el router): <b>' + PF.e(bhtxt) + '</b> · CPU ' + PF.n(d.cpu) + '% · RAM libre ' + d.memf + '/' + d.memt + ' MiB</div>';

	/* secciones desplegables */
	var nW = d.wifi.filter(function(w){ return caps.indexOf(w.mac.toLowerCase()) < 0; }).length;
	h += '<details class="pf-dp"><summary>Puertos Ethernet y contadores</summary><div class="pf-det">' + pintaPuertos(d.ports) + '</div></details>';
	h += '<details class="pf-dp" open><summary>Clientes WiFi (' + nW + ')</summary><div class="pf-det">' + (pintaWifi(d.wifi, caps, false) || vac("Ningún cliente WiFi asociado a este nodo.")) + '</div></details>';
	h += '<details class="pf-dp"><summary>Clientes por cable (' + d.wired.length + ')</summary><div class="pf-det">' + (pintaWired(d.wired) || vac("Ningún equipo cableado tras este nodo.")) + '</div></details>';
	h += '<details class="pf-dp"><summary>USB y servicios</summary><div class="pf-det">' + pintaUsb(d.usb, d.svc, d.ent) + '</div></details>';

	/* actualizar firmware */
	h += '<details class="pf-dp"><summary>Actualizar firmware</summary><div class="pf-det">';
	h += '<div class="pf-q">Firmware actual: <b>' + PF.e(d.fw) + '</b>. Selecciona una imagen (.pkgtb) del USB del router para este modelo.</div>';
	var mine = (fwlist || []).filter(function(f){ return f.name.replace(/[_-]/g,"").toUpperCase().indexOf(d.model.replace(/[_-]/g,"").toUpperCase()) >= 0; });
	if(mine.length){
		h += '<select id="fw_' + ipu + '" class="input_option" style="max-width:420px">' +
			mine.map(function(f){ return '<option value="' + PF.e(f.path) + '">' + PF.e(f.name) + ' (' + PF.bytes(f.size) + ')</option>'; }).join("") + '</select> ';
		h += '<input type="button" class="button_gen" value="Flashear este nodo" onclick="accFlash(\'' + ipu + '\',\'' + PF.e(nd.ip) + '\',\'' + PF.e(d.model) + '\')"/>';
		h += '<div class="pf-q" style="margin-top:6px;color:#f5c04a">⚠ El nodo validará la imagen, la grabará y se reiniciará (~1-2 min, con re-onboarding). No apagues nada durante el proceso.</div>';
	} else {
		h += vac("No se han encontrado imágenes .pkgtb para " + PF.e(d.model) + " en " + PF.e((D && D.destino) ? D.destino.fwdir : "") + ". Copia el firmware al USB del router.");
	}
	h += '</div></details>';
	h += '</div>';
	return h;
}

function b64(v){ try { return btoa(unescape(encodeURIComponent(v == null ? "" : v))); } catch(e){ return btoa(v || ""); } }
function pintaDestino(dc){
	dc = dc || {};
	function f(id, val, ph, tipo){ return '<input type="' + (tipo || "text") + '" id="' + id + '" value="' + PF.e(val || "") + '" placeholder="' + PF.e(ph || "") + '" class="input_option" style="width:280px"/>'; }
	var h = '<details class="pf-dp"><summary>Destino de las copias de seguridad (SMB / FTP)</summary><div class="pf-det">' +
		'<div class="pf-q" style="margin-bottom:6px">Configura dónde se guardan las copias de los nodos. Se almacena solo en el router (<b>aimesh.conf</b>, permisos 600). Deja una contraseña vacía para conservar la actual.</div>' +
		'<table class="pf-t">' +
		'<tr><th style="width:28%">SMB · carpeta (UNC)</th><td>' + f("d_smb_unc", dc.smb_unc, "//192.168.1.10/backups") + '</td></tr>' +
		'<tr><th>SMB · usuario</th><td>' + f("d_smb_user", dc.smb_user, "usuario") + '</td></tr>' +
		'<tr><th>SMB · contraseña</th><td>' + f("d_smb_pass", "", dc.smb_pass ? "(guardada — escribe para cambiarla)" : "", "password") + '</td></tr>' +
		'<tr><th>SMB · subcarpeta</th><td>' + f("d_smb_path", dc.smb_path, "aimesh-backup") + '</td></tr>' +
		'<tr><th>FTP · servidor</th><td>' + f("d_ftp_host", dc.ftp_host, "192.168.1.10") + '</td></tr>' +
		'<tr><th>FTP · usuario</th><td>' + f("d_ftp_user", dc.ftp_user, "usuario") + '</td></tr>' +
		'<tr><th>FTP · contraseña</th><td>' + f("d_ftp_pass", "", dc.ftp_pass ? "(guardada — escribe para cambiarla)" : "", "password") + '</td></tr>' +
		'<tr><th>FTP · ruta</th><td>' + f("d_ftp_path", dc.ftp_path, "/aimesh-backup") + '</td></tr>' +
		'</table><div style="margin-top:8px"><input type="button" class="button_gen" id="b_dest" value="Guardar destino"/></div>' +
		'</div></details>';
	PF.id("destino").innerHTML = h;
	PF.id("b_dest").onclick = guardarDestino;
}
function guardarDestino(){
	var campos = ["smb_unc", "smb_user", "smb_pass", "smb_path", "ftp_host", "ftp_user", "ftp_pass", "ftp_path"], parts = [];
	campos.forEach(function(k){
		var el = PF.id("d_" + k); if(!el) return;
		if((k === "smb_pass" || k === "ftp_pass") && el.value === "") return;  // vacío = conservar la actual
		parts.push(k + ":" + b64(el.value));
	});
	var btn = PF.id("b_dest"); btn.disabled = true; btn.value = "Guardando…";
	PF.orden("aimeshrmel_cfgdest_" + b64(parts.join("&")));
	PF.id("pf_msg").textContent = "Guardando el destino de copias…";
	setTimeout(function(){ carga(); }, 3000);
}
function pinta(j){
	D = j;
	var caps = (j.capmacs || "").split(/\s+/).filter(Boolean);
	PF.id("c").textContent = "AiMesh Rmel v" + j.v + "  ·  " + j.router.model + "  ·  FW " + j.router.fw + "  ·  " +
		j.resumen.on + " nodo(s) en línea / " + j.resumen.off + " sin acceso" +
		(j.resumen.fuera ? " / " + j.resumen.fuera + " fuera de la malla" : "") + "  ·  lectura " + PF.hora(j.ts);
	PF.id("cab2").innerHTML = "Red mesh — SSID por banda:&nbsp; " +
		band("2,4 GHz") + " " + PF.e(j.ssid.g24 || "–") + " &nbsp;&nbsp; " +
		band("5 GHz") + " " + PF.e(j.ssid.g5 || "–") +
		(j.ssid.g6 ? " &nbsp;&nbsp; " + band("6 GHz") + " " + PF.e(j.ssid.g6) : "") +
		(j.destino ? '<br>Destino de copias: ' + (j.destino.smb ? "SMB " : "") + (j.destino.ftp ? "FTP" : "") + ((j.destino.smb || j.destino.ftp) ? "" : "sin configurar (ver «Destino de las copias» abajo)") : "");
	PF.id("avcreds").innerHTML = j.creds ? "" :
		PF.avisos([{ n: "critico", t: "Sin credenciales de los nodos", d: "No puedo consultar ni gestionar los nodos por SSH.", a: "Desde el router: aimesh.sh creds <usuario> <clave_admin>   (o instala MerlinAU, de donde se toman solas)." }], "");
	pintaDestino(j.destinocfg);
	if(!j.nodes.length){ PF.id("nodos").innerHTML = vac("No se han detectado nodos AiMesh (asus_device_list vacío). ¿Es este el router principal/CAP?"); return; }
	PF.id("nodos").innerHTML = j.nodes.map(function(n){ return pintaNodo(n, caps, j.fw); }).join("");
}

/* acciones */
function accReboot(ipu, ip){ if(confirm("¿Reiniciar el nodo " + ip + "?\n\nDejará de dar servicio ~1 minuto.")) PF.orden("aimeshrmel_reboot_" + ipu); avisoAccion("Reinicio enviado a " + ip + "…"); }
function accReonboard(ipu, ip){ if(confirm("¿Forzar el re-onboarding del nodo " + ip + "?\n\nReconectará el backhaul con el router.")) PF.orden("aimeshrmel_reonboard_" + ipu); avisoAccion("Re-onboarding enviado a " + ip + "…"); }
function accBackup(ipu, ip){ if(confirm("¿Hacer copia de configuración (jffs + nvram, con permisos) del nodo " + ip + " y enviarla a SMB/FTP?")) { PF.orden("aimeshrmel_backup_" + ipu); vigilaAccion(); } }
function accFlash(ipu, ip, model){
	var sel = PF.id("fw_" + ipu); if(!sel || !sel.value){ alert("Selecciona primero una imagen."); return; }
	var name = sel.options[sel.selectedIndex].text;
	if(!confirm("FLASHEAR el nodo " + ip + " (" + model + ")\ncon:\n" + name + "\n\nEl nodo se reiniciará. NO apagues nada. ¿Continuar?")) return;
	if(!confirm("Última confirmación: vas a grabar firmware en " + ip + ".\n¿Seguro?")) return;
	PF.orden("aimeshrmel_flash_" + btoa(ip + "|" + sel.value));
	vigilaAccion();
}
function avisoAccion(t){ PF.id("pf_msg").textContent = t; setTimeout(carga, 4000); }
/* sigue el resultado de una accion (accion.json) */
function vigilaAccion(){
	var fin = Date.now() + 480000;
	(function mira(){ setTimeout(function(){ PF.leer("accion.json", function(a){
		if(a.ts > accTs){ accTs = a.ts;
			PF.id("pf_msg").textContent = "[" + PF.hora(a.ts) + "] " + a.accion + " " + a.ip + ": " + a.msg;
			if(a.estado === "curso" && Date.now() < fin) mira(); else carga();
		} else if(Date.now() < fin) mira();
	}, function(){ if(Date.now() < fin) mira(); }); }, 2500); })();
}

function carga(){ PF.leer("aimesh.json", pinta, function(){ if(!D) PF.id("pf_msg").textContent = "Todavía no hay datos. La primera lectura de los nodos tarda un momento."; }); }
function pintaUpd(j){
	updTs = j.ts;
	if(j.hay){ PF.id("upd").innerHTML = '<b style="color:#f5c04a">Hay versión nueva: ' + PF.e(j.remoto) + '</b> (tienes ' + PF.e(j.local) + ') ' +
		'<input type="button" class="button_gen" id="b_go" value="Actualizar"/>';
		PF.id("b_go").onclick = function(){ this.disabled = true; this.value = "Actualizando…"; PF.orden("aimeshrmel_actualizar"); PF.id("upd").innerHTML = "Actualizando… recarga (Ctrl+F5) en un minuto."; };
	} else if(j.remoto){ PF.id("upd").innerHTML = "Estás en la última versión (" + PF.e(j.local) + ")."; }
	else { PF.id("upd").innerHTML = "No se ha podido consultar el repositorio (¿sin internet?)."; }
}
function informePDF(){
	if(!D){ PF.id("pf_msg").textContent = "Espera a que carguen los datos de los nodos."; return; }
	var w = window.open("", "_blank");
	if(!w){ PF.id("pf_msg").textContent = "Permite las ventanas emergentes para generar el informe PDF."; return; }
	var logo = location.origin + "/user/aimeshrmel/logo.png";
	var css = PF.css +
		"@page{margin:2.8cm 1.1cm 1.2cm}" +
		"body{background:#fff;margin:0;color:#1c2427}" +
		/* marca de agua: logo transparente, centrado en cada pagina, girado 45 grados a la derecha */
		".rep-wm{position:fixed;top:0;left:0;width:100%;height:100%;display:flex;align-items:center;justify-content:center;z-index:0}" +
		".rep-wm img{width:62%;max-width:560px;opacity:.16;transform:rotate(45deg)}" +
		/* encabezado de pagina (se repite en cada hoja) */
		".rep-header{position:fixed;top:0;left:0;right:0;height:2.2cm;display:flex;align-items:center;gap:14px;box-sizing:border-box;background:#fff;border-bottom:1.5px solid #bbb;z-index:2}" +
		".rep-header img{height:1.5cm;width:auto;flex:none}.rep-hmeta{font-size:10.5px;color:#333;line-height:1.4}.rep-hmeta .pf-band{background:#e5eef7;color:#245}" +
		/* contenido por encima de la marca de agua; recuadros transparentes para que se vea */
		".rep-content{position:relative;z-index:1}.pf{width:auto;color:#1c2427}" +
		".pf h3,.pf b{color:#1c2427}.pf-q{color:#555}.pf-t th{color:#444}.pf-t th,.pf-t td{border-bottom:1px solid #ccc}" +
		".pf-nodo{background:transparent;border:1px solid #999;color:#1c2427}.pf-nodo.off{opacity:1}.pf-dp{background:transparent}.pf-det{color:#1c2427}" +
		".pf-p{background:rgba(120,130,135,.18);color:#1c2427}.pf-p.ok{background:rgba(47,107,71,.22)}.pf-p.off{background:rgba(107,47,47,.22)}.pf-p.aviso{background:rgba(138,101,22,.22)}.pf-p.mono{background:rgba(43,51,55,.12)}.pf-band{background:rgba(40,80,120,.15);color:#245}" +
		".pf-acc,.pf input,.pf select,#pf_msg,.pf-i{display:none!important}.pf-nodo,.pf-dp,table{break-inside:avoid}.pf-dp>summary{cursor:default}";
	var meta = PF.e(PF.id("c").textContent) + '<br>' + PF.id("cab2").innerHTML;
	var body =
		'<div class="rep-wm"><img src="' + logo + '" alt=""/></div>' +
		'<div class="rep-header"><img src="' + logo + '" alt="AiMesh Rmel"/><div class="rep-hmeta">' + meta + '</div></div>' +
		'<div class="rep-content"><div class="pf">' + PF.id("nodos").innerHTML + '</div></div>';
	w.document.write('<!DOCTYPE html><html><head><meta charset="utf-8"><title>Informe AiMesh Rmel</title><style>' + css + '</style></head><body>' + body + '</body></html>');
	w.document.close();
	var ds = w.document.querySelectorAll("details"); for(var i = 0; i < ds.length; i++) ds[i].open = true;
	w.focus();
	var imgs = w.document.images, n = imgs.length, loaded = 0, done = false, go = function(){ if(done) return; done = true; try { w.print(); } catch(e){} };
	if(!n){ setTimeout(go, 500); return; }
	var tick = function(){ if(++loaded >= n) setTimeout(go, 200); };
	for(var k = 0; k < n; k++){ if(imgs[k].complete) tick(); else { imgs[k].onload = tick; imgs[k].onerror = tick; } }
	setTimeout(go, 3000);
}
function inicio(){
	show_menu(); document.form.current_page.value = document.form.next_page.value = location.pathname.substring(1);
	carga(); setInterval(carga, 30000);
	PF.id("b_act").onclick = function(){ PF.pedir(this, "aimeshrmel_datos", "aimesh.json", D ? D.ts : 0, pinta, 90); };
	PF.id("b_upd").onclick = function(){ PF.pedir(this, "aimeshrmel_buscar", "buscar.json", updTs, pintaUpd); };
	PF.id("b_pdf").onclick = informePDF;
}
</script>
</body>
</html>
