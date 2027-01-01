<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<!-- dnsfailover-pagina -->
<head>
<meta http-equiv="X-UA-Compatible" content="IE=Edge"/>
<meta http-equiv="Content-Type" content="text/html; charset=utf-8"/>
<meta http-equiv="Pragma" content="no-cache"/>
<meta http-equiv="Expires" content="-1"/>
<link rel="shortcut icon" href="images/favicon.png"/>
<title>DNS FaiLover</title>
<link rel="stylesheet" type="text/css" href="index_style.css"/>
<link rel="stylesheet" type="text/css" href="form_style.css"/>
<script type="text/javascript" src="/js/jquery.js"></script>
<script type="text/javascript" src="/state.js"></script>
<script type="text/javascript" src="/general.js"></script>
<script type="text/javascript" src="/popup.js"></script>
<script type="text/javascript" src="/help.js"></script>
<script type="text/javascript" charset="utf-8" src="/user/dnsfailover/comun.js?v=0.1.0"></script>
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
<circle cx="128" cy="128" r="46" fill="none" stroke="#7cc4ff" stroke-width="9"/>
<path d="M82 128 A46 46 0 0 1 128 82" fill="none" stroke="#7cc4ff" stroke-width="9"/>
<line x1="128" y1="30" x2="128" y2="82" stroke="#5fc98b" stroke-width="7"/>
<line x1="174" y1="128" x2="226" y2="128" stroke="#5fc98b" stroke-width="7"/>
<rect x="104" y="14" width="48" height="26" rx="4" fill="#7cc4ff"/>
<rect x="216" y="104" width="26" height="48" rx="4" fill="#f5c04a"/>
<path d="M150 150 l40 40 m0 -26 l0 26 l-26 0" fill="none" stroke="#5fc98b" stroke-width="7" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
<span><span class="pf-head-t">DNS FaiLover</span><span class="pf-head-s">DIAZGZA · asus_scripts-rmel &#8599;</span></span>
</a>
<div style="margin:8px 0 10px" class="splitLine"></div>
<div class="pf">
<div class="pf-cab" style="display:flex;gap:8px;align-items:center;flex-wrap:wrap"><div id="c" style="flex:1"></div>
<input type="button" class="button_gen" id="b_act" value="Refrescar"/>
<input type="button" class="button_gen" id="b_upd" value="Buscar actualización"/></div>
<div id="upd" class="pf-q" style="margin-top:4px"></div>
<div id="estado"></div>
<div id="cfg"></div>
<div id="pf_msg" role="status"></div>
</div>
</td></tr></table></td></tr></table></td>
<td width="10" align="center" valign="top">&nbsp;</td></tr></table>
</form>
<div id="footer"></div>
<script type="text/javascript">
var D = null, updTs = 0;
function vac(t){ return '<div class="pf-vacio">' + t + '</div>'; }
function b64(v){ try { return btoa(unescape(encodeURIComponent(v == null ? "" : v))); } catch(e){ return btoa(v || ""); } }
function prov(k){ return (D && D.catalogo || []).filter(function(p){ return p.k === k; })[0]; }

function fi(t, v, cls){ return '<div class="pf-fi ' + (cls || "") + '"><div class="pf-ft">' + PF.e(t) + '</div><div class="pf-fv">' + v + '</div></div>'; }

function pintaEstado(j){
	var e = j.estado, st = e.est || "primario", fo = e.failover_activo;
	var h = '<div class="pf-card"><h3>Estado</h3>';
	h += '<div class="pf-f">';
	h += fi("Sirviendo", fo ? PF.pastilla("RESPALDO", "aviso") : PF.pastilla("PRIMARIO", "ok"), fo ? "off" : "ok");
	h += fi("Salud del primario " + PF.ayuda("Resultado del último chequeo al objetivo primario (la sede/servicio principal)."), e.salud_primario ? PF.pastilla("OK", "ok") : PF.pastilla("caído", "off"), e.salud_primario ? "ok" : "off");
	h += fi("IP pública (WAN) " + PF.ayuda("IP pública actual de este router, la que se publica normalmente."), PF.e(e.ip_publica || "–"));
	h += fi("IP de respaldo " + PF.ayuda("IP a la que se conmuta el DNS si el primario cae (p. ej. la otra sede)."), PF.e(e.backup_ip || "– (sin definir)"));
	h += '</div>';
	h += '<div class="pf-q">El dominio resuelve ahora a: <b>' + PF.e(e.resuelve || "¿?") + '</b> &nbsp;·&nbsp; último cambio ' + PF.desde(e.last_ts) +
		(e.last_rc === 0 ? ' ' + PF.pastilla("ok", "ok") : e.last_rc > 0 ? ' ' + PF.pastilla("error (" + e.last_rc + ")", "off") : '') + '</div>';
	var av = [];
	if(!j.cfg.prov) av.push({ n: "info", t: "Sin configurar", d: "Elige un proveedor DDNS y rellena sus datos abajo para empezar." });
	if(!j.inadyn && j.cfg.prov && j.cfg.prov !== "gandi") av.push({ n: "critico", t: "Falta inadyn", d: "No encuentro /usr/sbin/inadyn en el router; casi todos los proveedores lo usan (Gandi no)." });
	if(j.cfg.prov && (j.cfg.modo !== "redundancia") && !j.cfg.backup_ip) av.push({ n: "aviso", t: "Failover sin IP de respaldo", d: "Has elegido failover pero no hay IP de respaldo: no habrá a dónde conmutar." });
	h += PF.avisos(av, "Todo listo.");
	h += '<div class="pf-q">LocalCA: ' + (j.localca.hay ? ('detectado · dominio <b>' + PF.e(j.localca.dominio || "¿?") + '</b>' + (j.cfg.localca_deploy ? ' · desplegará el certificado al conmutar' : '')) : 'no detectado (la integración de certificados queda desactivada)') + '</div>';
	h += '</div>';
	PF.id("estado").innerHTML = h;
}

function row(lbl, inner, tip){ return '<div class="pf-row"><label>' + PF.e(lbl) + (tip ? PF.ayuda(tip) : "") + '</label>' + inner + '</div>'; }
function inp(id, v, ph, tipo){ return '<input type="' + (tipo || "text") + '" id="' + id + '" value="' + PF.e(v || "") + '" placeholder="' + PF.e(ph || "") + '" style="width:300px"/>'; }
function sel(id, v, opts){ return '<select id="' + id + '" style="width:314px">' + opts.map(function(o){ return '<option value="' + PF.e(o[0]) + '"' + (o[0] === v ? ' selected' : '') + '>' + PF.e(o[1]) + '</option>'; }).join("") + '</select>'; }

function pintaCfg(j){
	var c = j.cfg;
	var provOpts = [["", "— elige proveedor —"]].concat((j.catalogo || []).map(function(p){ return [p.k, p.n]; }));
	var h = '<div class="pf-card"><h3>Configuración</h3>';
	h += row("Modo", sel("f_modo", c.modo, [["ambos", "Ambos (redundancia + failover)"], ["redundancia", "Solo redundancia de proveedor"], ["failover", "Solo failover por salud"]]),
		"Redundancia: publica tu IP en un 2º proveedor. Failover: si el primario cae, publica la IP de respaldo. Ambos: las dos cosas.");
	h += row("Proveedor DDNS", sel("f_prov", c.prov, provOpts), "Proveedor del segundo DNS/DDNS. La mayoría usan inadyn; Gandi usa su API propia.");
	h += '<div id="pista" class="pf-q" style="margin:0 0 6px 160px"></div>';
	h += row("Host / FQDN", inp("f_host", c.host, "p.ej. casa.tudominio.com"), "Nombre a actualizar en el proveedor (dominio o subdominio completo).");
	h += '<div id="c_u">' + row("Usuario / ID / Zona", inp("f_cuser", c.cuser, ""), "Usuario, ID o zona según el proveedor (ver la pista de arriba).") + '</div>';
	h += '<div id="c_p">' + row("Clave / Token / API key", inp("f_cpass", "", c.cpass ? "(guardada — escribe para cambiarla)" : "", "password"), "Contraseña, token o API key del proveedor. Se guarda solo en el router (600).") + '</div>';
	h += '<div id="c_e">' + row("Extra (dominio Gandi / opciones)", inp("f_cextra", c.cextra, "Gandi: tu dominio. Custom: ddns-server=... etc."), "Gandi: el dominio base (tudominio.com). Custom/dyndns2: parámetros extra de inadyn.") + '</div>';
	h += '<div style="margin:10px 0 4px;border-top:1px solid #4a5a58;padding-top:8px"><b>Failover por salud</b></div>';
	h += row("Objetivo a vigilar", inp("f_health", c.health_host, "p.ej. https://casa.tudominio.com o 203.0.113.5"), "Qué se comprueba para saber si el primario está vivo: una URL, un host (ping) o host:puerto.");
	h += row("Tipo de chequeo", sel("f_htype", c.health_type, [["url", "URL (HTTPS/HTTP)"], ["ping", "Ping"], ["port", "Puerto TCP (host:puerto)"]]), "Cómo se comprueba el objetivo.");
	h += row("IP de respaldo", inp("f_backup", c.backup_ip, "IP pública de la otra sede (TRB)"), "IP a publicar cuando el primario cae. Normalmente la IP pública de la otra casa, que llega a los servicios por la VPN.");
	h += row("IP primaria (opcional)", inp("f_primary", c.primary_ip, "vacío = IP WAN automática"), "Déjalo vacío para usar la IP pública actual del router. Fíjala solo si quieres forzar una IP primaria concreta.");
	h += row("TTL (Gandi)", inp("f_ttl", c.ttl, "300"), "TTL del registro al usar Gandi. Más bajo = failover más rápido (pero más consultas).");
	h += '<div class="pf-row"><label>Desplegar cert con LocalCA ' + PF.ayuda("Al conmutar, pide a LocalCA desplegar el certificado comodín y recargar Caddy en la sede de respaldo.") + '</label><input type="checkbox" id="f_lca"' + (j.cfg.localca_deploy == 1 ? " checked" : "") + (j.localca.hay ? "" : " disabled") + '/></div>';
	h += '<div style="margin-top:10px"><input type="button" class="button_gen" id="b_save" value="Guardar configuración"/> <input type="button" class="button_gen" id="b_test" value="Probar ahora"/></div>';
	h += '</div>';
	PF.id("cfg").innerHTML = h;
	PF.id("f_prov").onchange = onProv;
	PF.id("b_save").onclick = guardar;
	PF.id("b_test").onclick = probar;
	onProv();
}

function onProv(){
	var k = PF.id("f_prov").value, p = prov(k), campos = p ? p.campos : "";
	PF.id("pista").innerHTML = p ? PF.e(p.pista) : "";
	PF.id("c_u").style.display = /u/.test(campos) ? "" : "none";
	PF.id("c_p").style.display = /p/.test(campos) ? "" : "none";
	PF.id("c_e").style.display = (k === "gandi" || k === "custom") ? "" : "none";
}

function pinta(j){
	D = j;
	PF.id("c").innerHTML = "DNS FaiLover v" + PF.e(j.v) + " · lectura " + PF.hora(j.ts);
	pintaEstado(j);
	pintaCfg(j);
}

function guardar(){
	var campos = { modo: "f_modo", prov: "f_prov", host: "f_host", cuser: "f_cuser", cpass: "f_cpass", cextra: "f_cextra", health_host: "f_health", health_type: "f_htype", backup_ip: "f_backup", primary_ip: "f_primary", ttl: "f_ttl" };
	var parts = [];
	for(var k in campos){ var el = PF.id(campos[k]); if(!el) continue;
		if(k === "cpass" && el.value === "") continue;  // vacío = conservar la actual
		parts.push(k + ":" + b64(el.value));
	}
	parts.push("localca_deploy:" + b64(PF.id("f_lca").checked ? "1" : "0"));
	PF.id("b_save").disabled = true; PF.id("b_save").value = "Guardando…";
	PF.id("pf_msg").textContent = "Guardando configuración…";
	PF.orden("dnsfailover_cfg_" + b64(parts.join("&")));
	setTimeout(carga, 3000);
}
function probar(){
	PF.id("pf_msg").textContent = "Publicando en el proveedor… (unos segundos)";
	PF.id("b_test").disabled = true; PF.id("b_test").value = "Probando…";
	PF.orden("dnsfailover_probar");
	setTimeout(carga, 6000);
}
function carga(){ PF.leer("dnsfailover.asp.json", pinta, function(){ PF.id("pf_msg").textContent = "No he podido leer los datos. Pulsa Refrescar."; }); }

function buscarAct(){
	PF.id("upd").textContent = "Buscando…"; PF.orden("dnsfailover_buscar");
	setTimeout(function(){ PF.leer("buscar.json", function(b){
		PF.id("upd").innerHTML = b.hay ? ('Hay versión nueva: <b>' + PF.e(b.remoto) + '</b> (tienes ' + PF.e(b.local) + '). <input type="button" class="button_gen" value="Actualizar ahora" onclick="PF.orden(\'dnsfailover_actualizar\');this.value=\'Actualizando…\';this.disabled=true;setTimeout(carga,9000)"/>')
			: ('Estás al día (v' + PF.e(b.local) + ').');
	}); }, 3500);
}

function inicio(){
	PF.id("b_act").onclick = carga;
	PF.id("b_upd").onclick = buscarAct;
	carga();
}
</script>
</body>
</html>
