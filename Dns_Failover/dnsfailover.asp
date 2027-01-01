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
<script type="text/javascript" charset="utf-8" src="/user/dnsfailover/comun.js?v=0.1.8"></script>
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
<div id="mgmt"></div>
<div id="reg"></div>
<div id="pf_msg" role="status"></div>
</div>
</td></tr></table></td></tr></table></td>
<td width="10" align="center" valign="top">&nbsp;</td></tr></table>
</form>
<div id="footer"></div>
<script type="text/javascript">
var D = null, updTs = 0;
var RES_MS = 0, resTimer = null, resInit = false, editCfg = false;
function vac(t){ return '<div class="pf-vacio">' + t + '</div>'; }
function autoSel(){
	var opts = [[0, "— desactivado —"], [10, "10 segundos"], [30, "30 segundos"], [60, "1 minuto"], [300, "5 minutos"]];
	return '<select id="f_auto" style="width:170px">' + opts.map(function(o){ return '<option value="' + o[0] + '"' + (o[0] * 1000 === RES_MS ? ' selected' : '') + '>' + o[1] + '</option>'; }).join("") + '</select>';
}
function refrescarResolv(){ PF.id("pf_msg").textContent = "Actualizando resolución DNS…"; PF.orden("dnsfailover_datos"); setTimeout(carga, 1800); }
function autoResolv(ms){
	RES_MS = ms; try { localStorage.setItem("dnsfo_res_ms", ms); } catch(e){}
	if(resTimer){ clearInterval(resTimer); resTimer = null; }
	if(ms > 0) resTimer = setInterval(refrescarResolv, ms);
}
function b64(v){ try { return btoa(unescape(encodeURIComponent(v == null ? "" : v))); } catch(e){ return btoa(v || ""); } }
function prov(k){ return (D && D.catalogo || []).filter(function(p){ return p.k === k; })[0]; }

function fi(t, v, cls){ return '<div class="pf-fi ' + (cls || "") + '"><div class="pf-ft">' + PF.e(t) + '</div><div class="pf-fv">' + v + '</div></div>'; }

function pintaEstado(j){
	var e = j.estado, st = e.est || "primario", fo = e.failover_activo;
	var cfgOk = !!j.cfg.prov, en = j.cfg.enabled == 1;
	var estBadge = !cfgOk ? PF.pastilla("SIN CONFIGURAR", "info") : (en ? PF.pastilla("ACTIVO", "ok") : PF.pastilla("EN PAUSA", "off"));
	var btnTxt = en ? "⏸ Pausar failover" : "▶ Activar failover";
	var h = '<div class="pf-card"><div style="display:flex;align-items:center;gap:8px;flex-wrap:wrap;margin-bottom:6px">';
	h += '<h3 style="margin:0;flex:1">Estado ' + estBadge + ' ' + PF.ayuda("SIN CONFIGURAR: elige un proveedor abajo. EN PAUSA: está configurado pero no tocará el DNS (útil para dejarlo listo sin que actúe). ACTIVO: vigilando y listo para conmutar.") + '</h3>';
	h += '<input type="button" class="button_gen" id="b_toggle" value="' + btnTxt + '"' + (cfgOk ? '' : ' disabled') + '/></div>';
	h += '<div class="pf-f">';
	h += fi("Sirviendo", fo ? PF.pastilla("RESPALDO", "aviso") : PF.pastilla("PRIMARIO", "ok"), fo ? "off" : "ok");
	h += fi("Salud del primario " + PF.ayuda("Resultado del último chequeo al objetivo primario (la sede/servicio principal)."), e.salud_primario ? PF.pastilla("OK", "ok") : PF.pastilla("caído", "off"), e.salud_primario ? "ok" : "off");
	h += fi("IP pública (WAN) " + PF.ayuda("IP pública actual de este router, la que se publica normalmente."), PF.e(e.ip_publica || "–"));
	var bdisp = e.backup_ip ? (PF.e(e.backup_ip) + (e.backup_resuelto && e.backup_resuelto !== e.backup_ip ? ' <span class="pf-q">→ ' + PF.e(e.backup_resuelto) + '</span>' : '')) : "– (sin definir)";
	h += fi("Respaldo " + PF.ayuda("A dónde conmuta el DNS si el primario cae. Si pusiste un nombre, se muestra también la IP a la que resuelve ahora mismo."), bdisp);
	h += '</div>';
	// --- resolución DNS por dominio (TRB vs remota) ---
	var rm = e.resuelve_map || [];
	h += '<div style="display:flex;align-items:center;gap:8px;flex-wrap:wrap;margin-top:10px">';
	h += '<b style="flex:1">Resolución DNS actual ' + PF.ayuda("A qué IP resuelve AHORA MISMO cada dominio (preguntando a 1.1.1.1). Te dice si el tráfico va a TRB (casa principal) o a la sede remota de respaldo.") + '</b>';
	h += '<input type="button" class="button_gen" id="b_resolv" value="↻ Actualizar"/></div>';
	if(rm.length){
		h += '<div class="pf-f">';
		rm.forEach(function(r){
			var dest = "";
			if(r.ip && r.ip === e.ip_publica) dest = ' ' + PF.pastilla("→ TRB", "ok");
			else if(r.ip && e.backup_resuelto && r.ip === e.backup_resuelto) dest = ' ' + PF.pastilla("→ REMOTA", "aviso");
			h += fi(r.h, PF.e(r.ip || "— (no resuelve)") + dest);
		});
		h += '</div>';
	} else {
		h += '<div class="pf-q">' + (j.cfg.host ? PF.e(e.resuelve || "— (sin resolver)") : "Rellena «Host / FQDN» abajo para ver la resolución.") + '</div>';
	}
	h += '<div class="pf-q" style="margin-top:2px">IP de TRB (esta WAN): <b>' + PF.e(e.ip_publica || "–") + '</b> &nbsp;·&nbsp; IP remota (respaldo): <b>' + PF.e(e.backup_resuelto || e.backup_ip || "– (sin definir)") + '</b></div>';
	h += '<details class="pf-dp" id="dp_auto"><summary>Auto‑actualizar resolución ' + PF.ayuda("Relee la resolución cada cierto tiempo para ver la conmutación en vivo. La preferencia se recuerda en este navegador.") + '</summary><div class="pf-det"><label>Releer cada </label>' + autoSel() + '</div></details>';
	h += '<div class="pf-q">Última publicación: ' + PF.desde(e.last_ts) +
		(e.last_rc === 0 ? ' ' + PF.pastilla("ok", "ok") : e.last_rc > 0 ? ' ' + PF.pastilla("incidencia", "off") : '') +
		(e.last_msg ? ' — ' + PF.e(e.last_msg) : '') + '</div>';
	if(e.pend_n > 0 && e.pend_est){
		h += '<div class="pf-q" style="color:#f5c04a">⏳ Confirmando cambio a <b>' + PF.e(e.pend_est === "respaldo" ? "RESPALDO" : "PRIMARIO") + '</b> (' + e.pend_n + '/' + (j.cfg.hist_n || 3) + ' comprobaciones). ' + PF.ayuda("Histéresis en curso: la WAN ha cambiado pero aún no se ha conmutado. Conmutará cuando se alcance el nº de comprobaciones seguidas.") + '</div>';
	}
	var av = [];
	if(!j.cfg.prov) av.push({ n: "info", t: "Sin configurar", d: "Elige un proveedor DDNS y rellena sus datos abajo para empezar." });
	if(!j.inadyn && j.cfg.prov && j.cfg.prov !== "gandi") av.push({ n: "critico", t: "Falta inadyn", d: "No encuentro /usr/sbin/inadyn en el router; casi todos los proveedores lo usan (Gandi no)." });
	if(j.cfg.prov && (j.cfg.modo !== "redundancia") && !j.cfg.backup_ip) av.push({ n: "aviso", t: "Failover sin IP de respaldo", d: "Has elegido failover pero no hay IP de respaldo: no habrá a dónde conmutar." });
	if(cfgOk && !en) av.push({ n: "aviso", t: "En pausa", d: "Está configurado pero desactivado: no tocará el DNS. Pulsa «Activar failover» cuando quieras que empiece a vigilar." });
	h += PF.avisos(av, "Todo listo.");
	h += '<div class="pf-q">LocalCA: ' + (j.localca.hay ? ('detectado · dominio <b>' + PF.e(j.localca.dominio || "¿?") + '</b>' + (j.cfg.localca_deploy ? ' · desplegará el certificado al conmutar' : '')) : 'no detectado (la integración de certificados queda desactivada)') + '</div>';
	h += '</div>';
	PF.id("estado").innerHTML = h;
	var bt = PF.id("b_toggle"); if(bt) bt.onclick = function(){ toggleEnable(en); };
	var br = PF.id("b_resolv"); if(br) br.onclick = refrescarResolv;
	if(!resInit){ resInit = true; var sv = 0; try { sv = parseInt(localStorage.getItem("dnsfo_res_ms") || "0", 10) || 0; } catch(ex){} if(sv > 0) autoResolv(sv); }
	var fa = PF.id("f_auto"); if(fa) fa.onchange = function(){ autoResolv(parseInt(this.value, 10) * 1000); };
}
function toggleEnable(isOn){
	PF.id("pf_msg").textContent = isOn ? "Pausando el failover…" : "Activando el failover…";
	PF.orden("dnsfailover_" + (isOn ? "deshabilitar" : "habilitar"));
	setTimeout(carga, 2500);
}

function row(lbl, inner, tip){ return '<div class="pf-row"><label>' + PF.e(lbl) + (tip ? PF.ayuda(tip) : "") + '</label>' + inner + '</div>'; }
function inp(id, v, ph, tipo){ return '<input type="' + (tipo || "text") + '" id="' + id + '" value="' + PF.e(v || "") + '" placeholder="' + PF.e(ph || "") + '" style="width:300px"/>'; }
function sel(id, v, opts){ return '<select id="' + id + '" style="width:314px">' + opts.map(function(o){ return '<option value="' + PF.e(o[0]) + '"' + (o[0] === v ? ' selected' : '') + '>' + PF.e(o[1]) + '</option>'; }).join("") + '</select>'; }

function pintaCfg(j){
	var c = j.cfg;
	var provOpts = [["", "— elige proveedor —"]].concat((j.catalogo || []).map(function(p){ return [p.k, p.n]; }));
	var h = '<div class="pf-card"><h3>Configuración</h3>';
	h += row("Modo", sel("f_modo", c.modo, [["ambos", "Ambos (redundancia + failover)"], ["redundancia", "Solo redundancia de proveedor"], ["failover", "Solo failover por salud"]]),
		"Qué hace el addon. REDUNDANCIA: mantiene tu IP pública también en un 2º proveedor, así si el DNS de tu proveedor principal se cae, el dominio sigue resolviendo. FAILOVER: vigila un objetivo y, si cae, publica la IP de respaldo (la otra sede). AMBOS (recomendado): las dos cosas a la vez. Empieza por «Ambos».");
	h += row("Proveedor DDNS", sel("f_prov", c.prov, provOpts),
		"El SEGUNDO proveedor donde se publicará tu IP (distinto del principal, para que haya redundancia real). Elige uno donde tengas cuenta; al elegirlo, abajo aparece una pista con qué poner en Usuario y Clave. Casi todos usan inadyn; Gandi usa su propia API.");
	h += '<div id="pista" class="pf-q" style="margin:0 0 6px 160px"></div>';
	h += row("Host / FQDN", inp("f_host", c.host, "p.ej. casa.tudominio.com"),
		"El nombre DNS que este proveedor mantendrá apuntando a tu IP. Escríbelo COMPLETO (subdominio + dominio), p. ej. «casa.tudominio.com» o «tunombre.duckdns.org». Debe existir ya en el proveedor. Si usas LocalCA, lo normal es el mismo dominio del certificado.");
	h += '<div id="c_u">' + row("Usuario / ID / Zona", inp("f_cuser", c.cuser, ""),
		"El identificador de tu cuenta en el proveedor. Varía según cuál: en Cloudflare es la ZONA (tudominio.com); en No‑IP/Dynu/DynDNS tu USUARIO; en deSEC tu dominio. Mira la pista azul de arriba, que cambia con el proveedor elegido.") + '</div>';
	h += '<div id="c_p">' + row("Clave / Token / API key", inp("f_cpass", "", c.cpass ? "(guardada — escribe para cambiarla)" : "", "password"),
		"El secreto para actualizar: contraseña del servicio, TOKEN de API o API key, según el proveedor (lo generas en su web). En DuckDNS/dynv6/freemyip es el token; en Cloudflare un API Token con permiso Zona:DNS:Editar. Se guarda cifrado en el router (permisos 600) y el panel no lo vuelve a mostrar. Déjalo vacío para conservar el actual.") + '</div>';
	h += '<div id="c_e">' + row("Extra (dominio Gandi / opciones)", inp("f_cextra", c.cextra, "Gandi: tu dominio base, p.ej. tudominio.com"),
		"Solo para algunos: en GANDI escribe aquí tu dominio base (tudominio.com) — el addon calcula el nombre del registro a partir del Host. En «Personalizado (dyndns2)» pon los parámetros de inadyn (p. ej. ddns-server=..., ddns-path=...). En el resto, déjalo vacío.") + '</div>';
	h += '<div style="margin:10px 0 4px;border-top:1px solid #4a5a58;padding-top:8px"><b>Failover por salud</b> <span class="pf-q">(solo en modo Failover o Ambos)</span></div>';
	h += row("Tipo de chequeo", sel("f_htype", c.health_type, [["wan", "WAN pública (conmuta si cae a CG-NAT/4G)"], ["url", "URL (HTTPS/HTTP)"], ["ping", "Ping"], ["port", "Puerto TCP (host:puerto)"]]),
		"Cómo se decide que el primario ha caído. WAN PÚBLICA (recomendado para respaldo 4G): vigila la IP de tu propia WAN y conmuta en cuanto deja de ser pública (p. ej. cae a 4G con CG-NAT 10.x y ya no eres alcanzable desde fuera); no necesita objetivo. URL: pide una página (ignora el certificado). PING: ICMP (algunos ISP lo bloquean). PUERTO: abre host:puerto TCP (p. ej. 443).");
	h += '<div id="h_tgt">' + row("Objetivo a vigilar", inp("f_health", c.health_host, "p.ej. https://casa.tudominio.com o 203.0.113.5"),
		"Qué se comprueba para saber si el PRIMARIO sigue vivo (solo para URL/Ping/Puerto; «WAN pública» no lo usa). Pon algo que SOLO responda si la sede principal está en pie: su URL pública (https://...), su IP, o host:puerto. Truco: para failover entre 2 casas, vigila la OTRA casa desde cada router.") + '</div>';
	h += row("IP o host de respaldo", inp("f_backup", c.backup_ip, "IP o nombre DDNS de la otra sede (TRB)"),
		"A dónde se conmuta el DNS cuando el primario cae. Puedes poner una IP fija O MEJOR un NOMBRE (p. ej. el DDNS de la otra casa): el addon lo resuelve a su IP actual en cada conmutación, así sigue valiendo aunque la IP de la otra sede cambie. Normalmente apunta a tu otra casa, que alcanza los servicios de la caída por la VPN. Vacío = el failover no hace nada.");
	h += row("IP primaria (opcional)", inp("f_primary", c.primary_ip, "vacío = IP WAN automática"),
		"La IP que se publica cuando todo va bien. Déjala VACÍA para usar automáticamente la IP pública (WAN) de este router — es lo habitual. Rellénala solo si quieres forzar una IP primaria fija (p. ej. IP estática o la de otro equipo).");
	h += row("TTL (Gandi)", inp("f_ttl", c.ttl, "300"),
		"Tiempo de vida del registro DNS en segundos, SOLO cuando el proveedor es Gandi. Más bajo (p. ej. 120‑300) = la conmutación se propaga antes, pero genera más consultas DNS. 300 es un buen punto medio.");
	h += row("Confirmaciones antes de conmutar", inp("f_histn", c.hist_n, "3"),
		"HISTÉRESIS: nº de comprobaciones SEGUIDAS que deben coincidir antes de conmutar (y las mismas antes de volver). Evita vaivenes por microcortes de la WAN. La comprobación corre cada 5 min, así que 3 = la fibra debe llevar caída ~15 min sostenidos para pasar a la sede de respaldo, y recuperada ~15 min para volver. Pon 1 si quieres que conmute a la primera (no recomendado).");
	h += '<div class="pf-row"><label>Desplegar cert con LocalCA ' + PF.ayuda("Si está marcado, al conmutar a la sede de respaldo el addon le pide a LocalCA que despliegue el certificado comodín y recargue Caddy allí, para que HTTPS siga siendo válido. Requiere tener LocalCA instalado (si no, sale en gris).") + '</label><input type="checkbox" id="f_lca"' + (j.cfg.localca_deploy == 1 ? " checked" : "") + (j.localca.hay ? "" : " disabled") + '/></div>';
	h += '<div style="margin-top:10px">'
		+ '<input type="button" class="button_gen" id="b_edit" value="✏ Editar"/>'
		+ '<span id="g_edit" style="display:none">'
		+ '<input type="button" class="button_gen" id="b_save" value="Guardar configuración"/> '
		+ '<input type="button" class="button_gen" id="b_test" value="Probar ahora"/> '
		+ '<input type="button" class="button_gen" id="b_cancel" value="Cancelar"/></span>'
		+ '</div>';
	h += '</div>';
	PF.id("cfg").innerHTML = h;
	PF.id("f_prov").onchange = onProv;
	PF.id("f_htype").onchange = onHtype;
	PF.id("b_save").onclick = guardar;
	PF.id("b_test").onclick = probar;
	PF.id("b_edit").onclick = function(){ editCfg = true; aplicaModoCfg(); };
	PF.id("b_cancel").onclick = function(){ editCfg = false; carga(); };
	onProv();
	onHtype();
	aplicaModoCfg();
}
// bloquea/desbloquea los campos de Configuración según el modo edición
function aplicaModoCfg(){
	var cont = PF.id("cfg"); if(!cont) return;
	var ctrls = cont.querySelectorAll('input[id^="f_"], select[id^="f_"]');
	for(var i = 0; i < ctrls.length; i++){
		if(ctrls[i].id === "f_lca" && !(D && D.localca && D.localca.hay)) { ctrls[i].disabled = true; continue; }
		ctrls[i].disabled = !editCfg;
	}
	var ed = PF.id("b_edit"), ge = PF.id("g_edit");
	if(ed) ed.style.display = editCfg ? "none" : "";
	if(ge) ge.style.display = editCfg ? "" : "none";
}

function onHtype(){
	PF.id("h_tgt").style.display = PF.id("f_htype").value === "wan" ? "none" : "";
}

function onProv(){
	var k = PF.id("f_prov").value, p = prov(k), campos = p ? p.campos : "";
	PF.id("pista").innerHTML = p ? PF.e(p.pista) : "";
	PF.id("c_u").style.display = /u/.test(campos) ? "" : "none";
	PF.id("c_p").style.display = /p/.test(campos) ? "" : "none";
	PF.id("c_e").style.display = (k === "gandi" || k === "custom") ? "" : "none";
}

function pintaLog(j){
	var rows = (j.log || []).slice().reverse().map(function(l){
		return '<div style="font-family:Consolas,monospace;font-size:12px;color:#c4cdd1;padding:2px 0;border-bottom:1px solid #2b3337">' + PF.e(PF.hora(l.ts, true)) + ' &nbsp; ' + PF.e(l.m) + '</div>';
	}).join("");
	var vb = j.cfg.log_detallado == 1;
	var tools = '<div style="display:flex;gap:8px;align-items:center;flex-wrap:wrap;margin-bottom:6px">'
		+ '<label style="margin:0;display:flex;align-items:center;gap:4px"><input type="checkbox" id="f_verb"' + (vb ? " checked" : "") + '/> Modo detallado ' + PF.ayuda("Si está activo, el addon anota CADA comprobación (salud de la WAN, decisión e histéresis), no solo las conmutaciones. Útil para diagnosticar; genera más líneas.") + '</label>'
		+ '<span style="flex:1"></span>'
		+ '<input type="button" class="button_gen" id="b_logdl" value="⬇ Descargar"/>'
		+ '<input type="button" class="button_gen" id="b_logclr" value="🗑 Vaciar"/></div>';
	PF.id("reg").innerHTML = '<details class="pf-dp"><summary>Registro avanzado ' + PF.ayuda("Últimas acciones del addon: publicaciones, conmutaciones, errores y avisos. Lo más reciente, arriba.") + '</summary><div class="pf-det">' + tools + '<div style="max-height:320px;overflow:auto">' + (rows || vac("Sin registro todavía.")) + '</div></div></details>';
	var v = PF.id("f_verb"); if(v) v.onchange = function(){ setCfgUno("log_detallado", this.checked ? "1" : "0"); };
	var d = PF.id("b_logdl"); if(d) d.onclick = descargarLog;
	var c = PF.id("b_logclr"); if(c) c.onclick = vaciarLog;
}
function setCfgUno(k, v){ PF.orden("dnsfailover_cfg_" + b64(k + ":" + b64(v))); setTimeout(carga, 1500); }
function descargarLog(){
	var txt = (D && D.log || []).map(function(l){ return PF.hora(l.ts, true) + "  " + l.m; }).join("\n");
	var a = document.createElement("a"); a.href = URL.createObjectURL(new Blob([txt || "(sin registro)"], { type: "text/plain" }));
	a.download = "dnsfailover-registro.txt"; document.body.appendChild(a); a.click();
	setTimeout(function(){ URL.revokeObjectURL(a.href); a.remove(); }, 1000);
}
function vaciarLog(){ if(!confirm("¿Vaciar el registro?")) return; PF.id("pf_msg").textContent = "Vaciando registro…"; PF.orden("dnsfailover_logvaciar"); setTimeout(carga, 1500); }

function pintaMgmt(j){
	var bks = j.backups || [];
	var h = '<details class="pf-dp"><summary>Copias de seguridad de la configuración ' + PF.ayuda("Guarda y restaura la configuración del addon en el propio router. Los secretos (claves/tokens) NO salen del router. Se conservan las 10 últimas copias.") + '</summary><div class="pf-det">';
	h += '<div style="display:flex;gap:8px;flex-wrap:wrap;margin-bottom:8px"><input type="button" class="button_gen" id="b_bkmk" value="➕ Crear copia ahora"/><input type="button" class="button_gen" id="b_bkdl" value="⬇ Descargar config (sin secretos)"/></div>';
	if(bks.length){
		h += '<div class="pf-f">';
		bks.forEach(function(f){
			h += '<div class="pf-row" style="align-items:center"><label style="font-family:Consolas,monospace;font-size:12px;flex:1">' + PF.e(f) + '</label><input type="button" class="button_gen" data-bk="' + PF.e(f) + '" value="Restaurar"/></div>';
		});
		h += '</div>';
	} else {
		h += vac("Aún no hay copias. Pulsa «Crear copia ahora».");
	}
	h += '</div></details>';
	PF.id("mgmt").innerHTML = h;
	var mk = PF.id("b_bkmk"); if(mk) mk.onclick = crearCopia;
	var dl = PF.id("b_bkdl"); if(dl) dl.onclick = descargarConf;
	Array.prototype.forEach.call(PF.id("mgmt").querySelectorAll("[data-bk]"), function(b){ b.onclick = function(){ restaurar(this.getAttribute("data-bk")); }; });
}
function crearCopia(){ PF.id("pf_msg").textContent = "Creando copia…"; PF.orden("dnsfailover_confbackup"); setTimeout(carga, 1800); }
function restaurar(f){ if(!confirm("¿Restaurar la configuración desde «" + f + "»?\nSe sustituirá la configuración actual.")) return; PF.id("pf_msg").textContent = "Restaurando…"; PF.orden("dnsfailover_confrestore_" + b64(f)); setTimeout(carga, 2000); }
function descargarConf(){
	var c = (D && D.cfg) || {}, lines = [];
	for(var k in c){ if(k === "cpass") continue; lines.push(k + "=" + (c[k] == null ? "" : c[k])); }
	var txt = "# DNS FaiLover - configuración (sin secretos)\n" + lines.join("\n") + "\n";
	var a = document.createElement("a"); a.href = URL.createObjectURL(new Blob([txt], { type: "text/plain" }));
	a.download = "dnsfailover-config.txt"; document.body.appendChild(a); a.click();
	setTimeout(function(){ URL.revokeObjectURL(a.href); a.remove(); }, 1000);
}
function pinta(j){
	D = j;
	PF.id("c").innerHTML = "DNS FaiLover v" + PF.e(j.v) + " · lectura " + PF.hora(j.ts);
	pintaEstado(j);
	pintaCfg(j);
	pintaMgmt(j);
	pintaLog(j);
}

function guardar(){
	var campos = { modo: "f_modo", prov: "f_prov", host: "f_host", cuser: "f_cuser", cpass: "f_cpass", cextra: "f_cextra", health_host: "f_health", health_type: "f_htype", backup_ip: "f_backup", primary_ip: "f_primary", ttl: "f_ttl", hist_n: "f_histn" };
	var parts = [];
	for(var k in campos){ var el = PF.id(campos[k]); if(!el) continue;
		if(k === "cpass" && el.value === "") continue;  // vacío = conservar la actual
		parts.push(k + ":" + b64(el.value));
	}
	parts.push("localca_deploy:" + b64(PF.id("f_lca").checked ? "1" : "0"));
	PF.id("b_save").disabled = true; PF.id("b_save").value = "Guardando…";
	PF.id("pf_msg").textContent = "Guardando configuración…";
	PF.orden("dnsfailover_cfg_" + b64(parts.join("&")));
	editCfg = false;   // al recargar, vuelve a quedar bloqueado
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
	show_menu();
	document.form.current_page.value = document.form.next_page.value = location.pathname.substring(1);
	PF.id("b_act").onclick = carga;
	PF.id("b_upd").onclick = buscarAct;
	carga();
}
</script>
</body>
</html>
