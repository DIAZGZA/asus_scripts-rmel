<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head>
<meta http-equiv="X-UA-Compatible" content="IE=Edge"/>
<meta http-equiv="Content-Type" content="text/html; charset=utf-8" />
<meta http-equiv="Pragma" content="no-cache">
<meta http-equiv="Expires" content="-1">
<link rel="shortcut icon" href="images/favicon.png">
<link rel="icon" href="images/favicon.png">
<title>LocalCA - Autoridad de Certificacion</title>
<link rel="stylesheet" type="text/css" href="index_style.css">
<link rel="stylesheet" type="text/css" href="form_style.css">
<style>
#lc_wrap{width:760px}
.lc-head{display:flex;align-items:center;justify-content:space-between;background:linear-gradient(135deg,#0a2436 0%,#154a52 55%,#4D595D 140%);border-radius:10px;padding:12px 16px;margin-bottom:6px;color:#fff}
.lc-head .lc-logo{display:flex;align-items:center;gap:12px}
.lc-head h1{font:bolder 22px Arial;margin:0;color:#fff}
.lc-head .lc-sub{font:11px Arial;color:#bfe0d8;margin-top:2px}
.lc-sys{font:12px Arial;text-align:right;color:#dce6f5;line-height:1.5}
.lc-sys b{color:#fff}
.lc-sig{font:10px Arial;color:#8ab0a0;text-align:right;margin:0 2px 10px 0}
.lc-cards{display:flex;gap:10px;margin-bottom:12px;flex-wrap:wrap}
.lc-card{flex:1;min-width:220px;background:#4D595D;border-radius:10px;padding:10px 12px;color:#fff}
.lc-card h3{font:bolder 13px Arial;margin:0 0 6px;color:#cfe3f5;border-bottom:1px solid #6b8fa3;padding-bottom:4px}
.lc-card .lc-kv{font:12px Arial;margin:2px 0;color:#e6edf3}
.lc-card .lc-kv b{color:#fff}
.lc-ok{color:#2ecc40;font-weight:bolder}.lc-no{color:#ff851b;font-weight:bolder}
.lc-bar{display:flex;align-items:center;gap:8px;margin:4px 0 12px;font:12px Arial;color:#fff;flex-wrap:wrap}
.lc-btn{background:#2F3A3E;border:1px solid #000;color:#fff;border-radius:6px;padding:5px 11px;cursor:pointer;font:bolder 12px Arial}
.lc-btn:hover{background:#475A5F}
.lc-btn.p{background:#156a3a;border-color:#0c3b20}.lc-btn.p:hover{background:#1f8f50}
.lc-btn.d{background:#7a2230;border-color:#45121a}.lc-btn.d:hover{background:#a12e40}
.lc-sec{background:#4D595D;border-radius:10px;padding:10px 12px;margin-bottom:12px;color:#fff}
.lc-sec h2{font:bolder 14px Arial;margin:0 0 8px;color:#fff;border-bottom:1px solid #6b8fa3;padding-bottom:5px}
.lc-tbl{width:100%;border-collapse:collapse;font:12px Arial}
.lc-tbl th{background:#2F3A3E;color:#fff;padding:5px;font:bolder 11px Arial;text-align:left;border-bottom:1px solid #6b8fa3}
.lc-tbl td{padding:5px;border-bottom:1px solid #3a474c;color:#e6edf3;vertical-align:middle}
.lc-tbl tr:hover td{background:#56676d}
.lc-badge{display:inline-block;padding:1px 7px;border-radius:10px;font:bolder 10px Arial;color:#fff}
.lc-b-srv{background:#1f6fff}.lc-b-cli{background:#8e44ad}.lc-b-le{background:#156a3a}.lc-b-otro{background:#9aa5ab}
.lc-st-ok{color:#2ecc40;font-weight:bolder}.lc-st-rev{color:#ff6b6b;font-weight:bolder;text-decoration:line-through}
.lc-note{background:#3a474c;border-left:3px solid #ffd21f;border-radius:5px;padding:8px 10px;font:11px Arial;color:#dce6f5;margin-bottom:12px}
.lc-note code{font-family:Consolas,monospace;color:#ffe58a}
.lc-dot{display:inline-block;width:9px;height:9px;border-radius:50%;margin-right:4px;vertical-align:middle}
.lc-in{background:#2F3A3E;border:1px solid #1F2D35;color:#fff;border-radius:5px;padding:4px 7px;font:12px Consolas,monospace;width:94%}
.lc-off{display:inline-block;padding:1px 6px;border-radius:9px;font:bolder 9px Arial;color:#fff;background:#9aa5ab;margin-left:5px}
</style>
<script language="JavaScript" type="text/javascript" src="/js/jquery.js"></script>
<script language="JavaScript" type="text/javascript" src="/js/httpApi.js"></script>
<script language="JavaScript" type="text/javascript" src="/state.js"></script>
<script language="JavaScript" type="text/javascript" src="/general.js"></script>
<script language="JavaScript" type="text/javascript" src="/popup.js"></script>
<script language="JavaScript" type="text/javascript" src="/help.js"></script>
<script language="JavaScript" type="text/javascript" src="/client_function.js"></script>
<script language="JavaScript" type="text/javascript" src="/validator.js"></script>
<script>
var $j = jQuery;
var localca = null;
var lc_timer = null;

function lc_esc(x){return (""+(x==null?"":x)).replace(/&/g,"&amp;").replace(/</g,"&lt;").replace(/>/g,"&gt;");}

function lc_render(){
	if(!localca) return;
	// tarjeta CA
	var ca=localca.ca||{};
	var caH='';
	if(ca.exists){
		caH ='<div class="lc-kv">Estado: <b class="lc-ok">Activa</b></div>';
		caH+='<div class="lc-kv">Nombre: <b>'+lc_esc(ca.name)+'</b></div>';
		caH+='<div class="lc-kv">Caduca: <b>'+lc_esc(ca.expiry)+'</b></div>';
		caH+='<div class="lc-kv" style="margin-top:6px"><button type="button" class="lc-btn" onclick="lc_dlca();">&#8681; Descargar CA raiz (.crt)</button></div>';
	}else{
		caH ='<div class="lc-kv">Estado: <b class="lc-no">Sin CA</b></div>';
		caH+='<div class="lc-kv" style="margin-top:6px"><button type="button" class="lc-btn p" onclick="lc_cainit();">Crear CA raiz</button></div>';
	}
	$j("#lc_ca").html(caH);
	// tarjeta ACME / Let's Encrypt
	var ac=localca.acme||{};
	var acH ='<div class="lc-kv">acme.sh: <b class="'+(ac.installed?'lc-ok">instalado '+lc_esc(ac.version):'lc-no">no instalado')+'</b></div>';
	acH+='<div class="lc-kv">Proveedor DNS: <b>'+(ac.dns?lc_esc(ac.dns):'-')+'</b></div>';
	acH+='<div class="lc-kv">Credenciales: <b class="'+(ac.dnsok?'lc-ok">configuradas':'lc-no">sin configurar')+'</b></div>';
	$j("#lc_acme").html(acH);
	// tarjeta proxy
	var px=localca.proxy||{};
	var pxH ='<div class="lc-kv">Backend: <b>'+lc_esc(px.backend||'none')+'</b></div>';
	pxH+='<div class="lc-kv">Destino: <b>'+(px.dir?lc_esc(px.dir):'-')+'</b></div>';
	pxH+='<div class="lc-kv" style="margin-top:6px"><button type="button" class="lc-btn" onclick="lc_setproxy();">Cambiar backend</button></div>';
	$j("#lc_proxy").html(pxH);
	// tabla de certificados
	var certs=localca.certs||[];
	var rows='';
	if(!certs.length){
		rows='<tr><td colspan="5" style="text-align:center;color:#9fb3c8">No hay certificados emitidos todavia.</td></tr>';
	}
	for(var i=0;i<certs.length;i++){
		var c=certs[i];
		var tb={servidor:'lc-b-srv',cliente:'lc-b-cli',letsencrypt:'lc-b-le'}[c.type]||'lc-b-otro';
		var stc=(c.status==='revocado')?'lc-st-rev':'lc-st-ok';
		var acts='';
		if(c.status!=='revocado' && c.src==='ca'){ acts+='<button type="button" class="lc-btn d" onclick="lc_revoke(\''+lc_esc(c.cn)+'\');">Revocar</button> '; }
		if((px.backend&&px.backend!=='none')){ acts+='<button type="button" class="lc-btn" onclick="lc_deploy(\''+lc_esc(c.cn)+'\');">Desplegar</button> '; }
		if(c.type==='cliente' && c.p12){ acts+='<span style="font:10px Arial;color:#9fb3c8">.p12 en router</span>'; }
		rows+='<tr><td><b>'+lc_esc(c.cn)+'</b></td>'
			+'<td><span class="lc-badge '+tb+'">'+lc_esc(c.type)+'</span></td>'
			+'<td>'+lc_esc(c.expiry||'-')+'</td>'
			+'<td class="'+stc+'">'+lc_esc(c.status)+'</td>'
			+'<td>'+acts+'</td></tr>';
	}
	$j("#lc_certs").html(rows);
	$j("#lc_model").html(lc_esc(localca.model||''));
	$j("#lc_time").html(lc_esc(localca.time||''));
	lc_renderDns();
	lc_renderCaddy();
	lc_renderBackups();
}

// --- DNS local (split-horizon): tabla tipo DHCP de dispositivos en linea ---
function lc_dnsRow(host,ip,mapped,idx,offline){
	var dom=(localca&&localca.domain)?localca.domain:'example.com';
	return '<tr><td><input class="lc-in" id="lc_h_'+idx+'" value="'+lc_esc(host)+'"></td>'
		+'<td style="color:#9fb3c8;font:12px Consolas,monospace">.'+lc_esc(dom)+'</td>'
		+'<td><b>'+lc_esc(ip)+'</b>'+(offline?'<span class="lc-off">offline</span>':'')+'</td>'
		+'<td><button type="button" class="lc-btn p" onclick="lc_dnsadd(\''+idx+'\',\''+lc_esc(ip)+'\');">Aplicar</button>'
		+(mapped?' <button type="button" class="lc-btn d" onclick="lc_dnsdel(\''+idx+'\');">Quitar</button> <span class="lc-ok">&#10003;</span>':'')
		+'</td></tr>';
}
function lc_renderDns(){
	if(!localca) return;
	var dom=localca.domain||'example.com';
	$j("#lc_dom1").text('.'+dom); $j("#lc_dom2").text(dom); $j("#lc_dom3").text('.'+dom);
	var w=localca.dnswild||'';
	$j("#lc_wip").val(w || (localca.lan_ip||''));
	$j("#lc_wstat").html(w?('<span class="lc-ok">&#10003; activo &rarr; '+lc_esc(w)+'</span>'):'<span style="color:#9fb3c8">desactivado</span>');
	var map={}; (localca.dnsmap||[]).forEach(function(m){ map[m.host]=m.ip; });
	var ip2host={}; for(var k in map){ ip2host[map[k]]=k; }
	var rows='', shown={};
	(localca.clients||[]).forEach(function(c,i){
		var mh=ip2host[c.ip]||'';
		var val=mh||c.host||'';
		if(mh) shown[mh]=1;
		rows+=lc_dnsRow(val,c.ip,!!mh,''+i,false);
	});
	(localca.dnsmap||[]).forEach(function(m,j){
		if(shown[m.host]) return;
		rows+=lc_dnsRow(m.host,m.ip,true,'m'+j,true);
	});
	if(!rows) rows='<tr><td colspan="4" style="text-align:center;color:#9fb3c8">No hay dispositivos en linea.</td></tr>';
	$j("#lc_dnsbody").html(rows);
}
// Refresca la lista de dispositivos en linea (regenera localca_data.js en el router)
function lc_refresh(){
	$j("#lc_dnsbody").html('<tr><td colspan="4" style="text-align:center;color:#9fb3c8">Actualizando lista de dispositivos...</td></tr>');
	lc_action("refresh", 4);
}
function lc_dnsadd(idx,ip){
	var el=document.getElementById('lc_h_'+idx); if(!el) return;
	var h=(el.value||'').trim(); if(!h){ alert('Escribe un hostname.'); return; }
	lc_action("dnsadd|"+h+"|"+ip, 8);
}
function lc_dnsdel(idx){
	var el=document.getElementById('lc_h_'+idx); if(!el) return;
	var h=(el.value||'').trim(); if(!h) return;
	if(!confirm("Quitar "+h+" del DNS local?")) return;
	lc_action("dnsdel|"+h+"|", 8);
}
function lc_dnswild(){
	var ip=($j("#lc_wip").val()||'').trim();
	if(!ip){ alert('Escribe la IP del proxy (normalmente el propio router si usas Caddy).'); return; }
	lc_action("dnswild|"+ip+"|", 8);
}
function lc_dnswildoff(){
	var d=(localca&&localca.domain)||'';
	if(!confirm("Desactivar el comodin *."+d+" ?")) return;
	lc_action("dnswild|off|", 8);
}

// --- Proxy inverso (Caddy): rutas host->backend + Basic Auth por host ---
function lc_renderCaddy(){
	if(!localca) return;
	var dom=localca.domain||'example.com';
	var cd=localca.caddy||{installed:0,running:0,routes:[]};
	var st;
	if(!cd.installed){
		st='<span class="lc-no">no instalado</span> <button type="button" class="lc-btn p" onclick="lc_caddyinstall();">Instalar Caddy</button>';
	}else{
		st=(cd.running?'<span class="lc-ok">&#9679; corriendo</span>':'<span class="lc-no">&#9679; parado</span>')
			+' <span style="color:#9fb3c8;font:11px Arial">'+lc_esc(cd.version||'')+'</span>';
	}
	$j("#lc_cdstat").html(st);
	var rt=cd.routes||[], rows='';
	// dominios conocidos (base + los de las rutas) para el datalist del formulario
	var doms=[dom], seen={}; seen[dom]=1;
	for(var k=0;k<rt.length;k++){ var rdk=rt[k].domain||dom; if(!seen[rdk]){ seen[rdk]=1; doms.push(rdk); } }
	var dl=''; for(var kk=0;kk<doms.length;kk++) dl+='<option value="'+lc_esc(doms[kk])+'">';
	$j("#lc_cddoms").html(dl);
	if(!($j("#lc_cddomain").val()||'').trim()) $j("#lc_cddomain").val(dom);
	for(var i=0;i<rt.length;i++){
		var r=rt[i];
		var rdom=r.domain||dom;
		var fqdn=r.fqdn||((r.host==='@')?rdom:(r.host+'.'+rdom));
		var sch=(r.scheme==='https')?('https'+(r.skipverify?' <span style="color:#9fb3c8">(sin verif.)</span>':'')):'http';
		var schval=(r.scheme==='https')?(r.skipverify?'https-noverify':'https'):'http';
		var authc=r.auth?('<span class="lc-ok" title="usuario: '+lc_esc(r.authuser)+'">&#128274; '+lc_esc(r.authuser)+'</span>'):'<span style="color:#9fb3c8">&mdash;</span>';
		var ha=lc_esc(r.host), da=lc_esc(rdom);
		var editb='<button type="button" class="lc-btn" onclick="lc_caddyedit(\''+ha+'\',\''+lc_esc(r.backend)+'\',\''+schval+'\',\''+da+'\');">Editar</button>';
		var authb=r.auth
			?'<button type="button" class="lc-btn d" onclick="lc_caddyauthoff(\''+ha+'\',\''+da+'\');">Quitar clave</button>'
			:'<button type="button" class="lc-btn" onclick="lc_caddyauth(\''+ha+'\',\''+da+'\');">Proteger</button>';
		var lanb=r.lanonly
			?'<button type="button" class="lc-btn" title="Abrir tambien desde internet" onclick="lc_caddylan(\''+ha+'\',\''+da+'\',\'off\');">Abrir a internet</button>'
			:'<button type="button" class="lc-btn" title="Restringir a la red local y VPN (bloquea internet)" onclick="lc_caddylan(\''+ha+'\',\''+da+'\',\'on\');">Solo LAN</button>';
		var lanc=r.lanonly?' <span class="lc-ok" title="Solo accesible desde la red local/VPN">&#127968; solo LAN</span>':' <span style="color:#9fb3c8" title="Accesible desde internet">&#127758; internet</span>';
		rows+='<tr><td><b>'+lc_esc(fqdn)+'</b></td>'
			+'<td style="font:12px Consolas,monospace">'+lc_esc(r.backend)+'</td>'
			+'<td>'+sch+'</td>'
			+'<td>'+authc+lanc+'</td>'
			+'<td>'+editb+' '+authb+' '+lanb+' <button type="button" class="lc-btn d" onclick="lc_caddydel(\''+ha+'\',\''+da+'\');">Quitar</button></td></tr>';
	}
	if(!rows) rows='<tr><td colspan="5" style="text-align:center;color:#9fb3c8">No hay rutas. Anade una abajo.</td></tr>';
	$j("#lc_cdbody").html(rows);
}
function lc_caddyadd(){
	var h=($j("#lc_cdhost").val()||'').trim().toLowerCase();
	var b=($j("#lc_cdback").val()||'').trim();
	var s=$j("#lc_cdscheme").val()||'http';
	var d=($j("#lc_cddomain").val()||'').trim().toLowerCase();
	if(!h){ alert('Escribe el host (subdominio) o @ para el dominio raiz.'); return; }
	if(h!=='@' && !/^[a-z0-9][a-z0-9-]*$/.test(h)){ alert('Host invalido (letras, numeros y guiones, o @ para el apex).'); return; }
	if(!/^[0-9a-zA-Z._-]+:[0-9]{1,5}$/.test(b)){ alert('Backend invalido. Usa ip:puerto, p.ej. 192.168.1.10:8123'); return; }
	if(d && !/^[a-z0-9.-]+\.[a-z]{2,}$/.test(d)){ alert('Dominio invalido (p.ej. ejemplo.com).'); return; }
	lc_action("caddyadd|"+h+"|"+b+"|"+s+"|"+d, 10);
}
function lc_caddyedit(h,b,s,d){
	$j("#lc_cdhost").val(h);
	$j("#lc_cdback").val(b);
	$j("#lc_cdscheme").val(s);
	$j("#lc_cddomain").val(d||'');
	$j("#lc_cdaddbtn").text("Guardar cambios");
	var el=document.getElementById('lc_cdhost');
	if(el&&el.scrollIntoView){ try{ el.scrollIntoView({behavior:'smooth',block:'center'}); }catch(e){ el.scrollIntoView(); } }
	var bk=document.getElementById('lc_cdback'); if(bk) bk.focus();
}
function lc_cdfqdn(h,d){ return (h==='@')?d:(h+'.'+d); }
function lc_caddydel(h,d){
	if(!confirm("Quitar la ruta "+lc_cdfqdn(h,d)+" de Caddy?")) return;
	lc_action("caddydel|"+h+"|"+(d||''), 8);
}
function lc_caddyauth(h,d){
	var u=prompt("Usuario para proteger "+lc_cdfqdn(h,d)+" (Basic Auth):",""); if(!u) return;
	if(u.indexOf('|')>=0){ alert('El usuario no puede contener el caracter |'); return; }
	var p=prompt("Contrasena para "+lc_cdfqdn(h,d)+":\n(en el router solo se guarda el hash bcrypt, nunca la contrasena)",""); if(!p) return;
	if(p.indexOf('|')>=0){ alert('La contrasena no puede contener el caracter |'); return; }
	lc_action("caddyauth|"+h+"|"+u+"|"+p+"|"+(d||''), 10);
}
function lc_caddyauthoff(h,d){
	if(!confirm("Quitar la proteccion usuario/contrasena de "+lc_cdfqdn(h,d)+"?")) return;
	lc_action("caddyauthoff|"+h+"|"+(d||''), 8);
}
function lc_caddylan(h,d,on){
	var msg=(on==='on')
		?"Restringir "+lc_cdfqdn(h,d)+" a la red local y VPN (se bloqueara el acceso desde internet)?"
		:"Abrir "+lc_cdfqdn(h,d)+" tambien a internet?";
	if(!confirm(msg)) return;
	lc_action("caddylan|"+h+"|"+on+"|"+(d||''), 8);
}
function lc_caddyinstall(){
	if(!confirm("Instalar Caddy en el router?\nDescargara el binario (~47MB) a /opt, creara el init y abrira el :443 en el firewall.")) return;
	lc_action("caddyinstall|||", 60, 62000);
}
// --- Copia de seguridad / restauracion ---
function lc_renderBackups(){
	if(!localca) return;
	var bk=localca.backups||[], rows='';
	for(var i=0;i<bk.length;i++){
		var kb=Math.max(1,Math.round((bk[i].size||0)/1024));
		rows+='<tr><td style="font:12px Consolas,monospace">'+lc_esc(bk[i].file)+'</td>'
			+'<td>'+kb+' KB</td>'
			+'<td><button type="button" class="lc-btn d" onclick="lc_restore(\''+lc_esc(bk[i].file)+'\');">Restaurar</button></td></tr>';
	}
	if(!rows) rows='<tr><td colspan="3" style="text-align:center;color:#9fb3c8">No hay copias todavia.</td></tr>';
	$j("#lc_bkbody").html(rows);
}
function lc_backup(){
	if(!confirm("Crear una copia de seguridad de LocalCA + Caddy?\n\nIncluye la CA (clave privada), certificados, credenciales DNS y las rutas de Caddy: CONTIENE SECRETOS. Se guarda en el router (600); sacala por SCP y guardala en lugar seguro.")) return;
	lc_action("backup|||", 12);
}
function lc_restore(f){
	if(!confirm("Restaurar desde "+f+" ?\n\nSOBRESCRIBE la CA, certificados, credenciales y rutas actuales por las de la copia. No se puede deshacer.")) return;
	lc_action("restore|"+f+"|", 12);
}

// True si el usuario esta escribiendo/seleccionando en un campo del panel:
// evita que el refresco automatico reconstruya las tablas y borre lo que teclea.
function lc_isEditing(){
	var a=document.activeElement; if(!a) return false;
	var tag=(a.tagName||'').toUpperCase();
	if(tag!=='INPUT'&&tag!=='SELECT'&&tag!=='TEXTAREA') return false;
	var w=document.getElementById('lc_wrap');
	return !!(w&&w.contains(a));
}
function lc_fetch(){
	$j.ajax({url:"/ext/LocalCA/localca_data.js",dataType:"script",cache:false,
		success:function(){ localca=(typeof window.localca!="undefined")?window.localca:localca;
			if(lc_isEditing()){ $j("#lc_live").html('<span class="lc-dot" style="background:#f1c40f"></span>en edicion (pausado)'); return; }
			lc_render();
			$j("#lc_live").html('<span class="lc-dot" style="background:#2ecc40"></span>datos al dia'); },
		error:function(){ $j("#lc_live").html('<span class="lc-dot" style="background:#ff6b6b"></span>sin datos'); }});
}

// --- acciones (via nvram LocalCA_action + service-event) ---
function lc_hex(s){
	var b=unescape(encodeURIComponent(s)), h="";
	for(var i=0;i<b.length;i++){ var c=b.charCodeAt(i).toString(16); h+=(c.length<2?"0":"")+c; }
	return h;
}
function lc_action(payload, wait, reloadMs){
	try{ if(document.activeElement&&document.activeElement.blur) document.activeElement.blur(); }catch(e){}
	var hex=lc_hex(payload);
	if(hex.length>110){ alert("El valor es demasiado largo para aplicarlo desde el panel (limite tecnico de la firmware). Usa SSH para esta accion."); return; }
	document.form.LocalCA_action.value=payload;
	document.form.action_script.value="start_LocalCAx"+hex;
	document.form.action_mode.value="apply";
	document.form.action_wait.value=""+wait;
	if(typeof showLoading==="function") showLoading(wait);
	document.form.submit();
	setTimeout(function(){ lc_fetch(); }, reloadMs||((wait+2)*1000));
}
function lc_cainit(){
	var n=prompt("Nombre de la CA raiz:", "LocalCA DIAZGZA Root"); if(n===null) return;
	lc_action("cainit|"+n+"|", 10);
}
function lc_dlca(){
	var p=(localca&&localca.rootca)||"";
	if(!p){ alert("Certificado de la CA no disponible todavia."); return; }
	try{
		var b=new Blob([p],{type:"application/x-x509-ca-cert"});
		var u=(window.URL||window.webkitURL).createObjectURL(b);
		var a=document.createElement("a");
		a.href=u; a.download="rootCA.crt";
		document.body.appendChild(a); a.click();
		setTimeout(function(){ (window.URL||window.webkitURL).revokeObjectURL(u); a.parentNode&&a.parentNode.removeChild(a); }, 1500);
	}catch(e){ alert("No se pudo generar la descarga: "+e); }
}
function lc_issueServer(){
	var cn=prompt("Nombre (CN) del servidor, p.ej. ha.example.com:",""); if(!cn) return;
	var san=prompt("SAN adicionales separados por coma (comodin/IP), opcional:\np.ej. *.example.com,192.168.1.1",""); if(san===null) san="";
	lc_action("server|"+cn+"|"+san, 10);
}
function lc_issueClient(){
	var cn=prompt("Nombre (CN) del cliente, p.ej. iPhone-DIAZGZA:",""); if(!cn) return;
	alert("Se generara un .p12 con contrasena aleatoria.\nPara obtener la contrasena desde SSH:\n  LocalCA p12pass "+cn);
	lc_action("client|"+cn+"|", 10);
}
function lc_issueLE(){
	if(!localca||!localca.acme||!localca.acme.dnsok){
		alert("Primero configura las credenciales DNS por SSH:\n  LocalCA acmedns dns_dynu <ClientId> <Secret>");
		return;
	}
	var dom=prompt("Dominio principal, p.ej. example.com:",""); if(!dom) return;
	var extra=prompt("Dominios adicionales (comodin), opcional:\np.ej. *.example.com",""); if(extra===null) extra="";
	if(!confirm("Emitir certificado Let's Encrypt para "+dom+" "+extra+"?\nPuede tardar 1-2 min por la propagacion DNS.")) return;
	lc_action("leissue|"+dom+"|"+extra, 120, 125000);
}
function lc_revoke(cn){
	if(!confirm("Revocar el certificado de "+cn+"? Esta accion no se puede deshacer.")) return;
	lc_action("revoke|"+cn+"|", 10);
}
function lc_deploy(cn){
	if(!confirm("Desplegar el certificado de "+cn+" al proxy?")) return;
	lc_action("deploy|"+cn+"|", 10);
}
function lc_setproxy(){
	var b=prompt("Backend de proxy: caddy, npm o none","none"); if(!b) return;
	lc_action("proxy|"+b+"|", 8);
}

// --- version / actualizacion ---
function lc_loadver(){
	$j.ajax({url:"/ext/LocalCA/detect_version.js",dataType:"script",cache:false,
		success:function(){ lc_showver(); }, error:function(){}});
}
function lc_showver(){
	var loc=(typeof verLocalCALocal!="undefined")?verLocalCALocal:"?";
	var srv=(typeof verLocalCAServer!="undefined")?verLocalCAServer:"";
	var upd=(typeof verLocalCAUpdate!="undefined")?verLocalCAUpdate:"none";
	var h='Version <b>'+lc_esc(loc)+'</b>';
	if(upd==="available"){
		h+=' &middot; <span style="color:#ffd21f">&#9888; actualizacion: '+lc_esc(srv)+'</span> <button type="button" class="lc-btn" onclick="lc_doupdate();">&#8681; Actualizar</button>';
	}else{
		h+=' &middot; <span style="color:#2ecc40">al dia</span>';
	}
	$j("#lc_ver").html(h);
}
function lc_checkupdate(){
	$j("#lc_ver").html('Buscando actualizaciones...');
	if(typeof showLoading==="function") showLoading(8);
	document.form.action_script.value="start_LocalCAcheckupdate";
	document.form.action_mode.value="apply";
	document.form.action_wait.value="8";
	document.form.submit();
	setTimeout(lc_loadver, 9000);
}
function lc_doupdate(){
	if(!confirm("Descargar e instalar la ultima version de LocalCA?")) return;
	if(typeof showLoading==="function") showLoading(25);
	document.form.action_script.value="start_LocalCAdoupdate";
	document.form.action_mode.value="apply";
	document.form.action_wait.value="25";
	document.form.submit();
	setTimeout(function(){ location.reload(); }, 26000);
}

function SetCurrentPage(){
	try{
		document.form.next_page.value = window.location.pathname.substring(1);
		document.form.current_page.value = window.location.pathname.substring(1);
	}catch(e){}
}
function initial(){
	SetCurrentPage();
	try{ show_menu(); }catch(e){}
	lc_loadver();
	lc_fetch();
	lc_timer=setInterval(lc_fetch, 8000);
}

</script>
</head>
<body onload="initial();">
<div id="TopBanner"></div>
<div id="Loading" class="popup_bg"></div>
<iframe name="hidden_frame" id="hidden_frame" src="about:blank" width="0" height="0" frameborder="0"></iframe>
<form method="post" name="form" id="ruleForm" action="/start_apply.htm" target="hidden_frame">
<input type="hidden" name="current_page" value="">
<input type="hidden" name="next_page" value="">
<input type="hidden" name="modified" value="0">
<input type="hidden" name="action_mode" value="apply">
<input type="hidden" name="action_wait" value="5">
<input type="hidden" name="first_time" value="">
<input type="hidden" name="action_script" value="">
<input type="hidden" name="LocalCA_action" value="">
<input type="hidden" name="preferred_lang" id="preferred_lang" value="<% nvram_get("preferred_lang"); %>">
<input type="hidden" name="firmver" value="<% nvram_get("firmver"); %>">
<input type="hidden" name="lan_ipaddr" value="<% nvram_get("lan_ipaddr"); %>">
<table class="content" align="center" cellpadding="0" cellspacing="0">
<tr>
<td width="17">&nbsp;</td>
<td valign="top" width="202">
<div id="mainMenu"></div>
<div id="subMenu"></div></td>
<td valign="top">
<div id="tabMenu" class="submenuBlock"></div>
<table width="98%" border="0" align="left" cellpadding="0" cellspacing="0">
<tr>
<td align="left" valign="top">
<table width="760px" border="0" cellpadding="5" cellspacing="0" bordercolor="#6b8fa3" class="FormTitle" id="FormTitle">
<tr>
<td bgcolor="#4D595D" colspan="3" valign="top">
<div id="lc_wrap">

<div class="lc-head">
	<div class="lc-logo">
		<svg width="54" height="54" viewBox="0 0 54 54" xmlns="http://www.w3.org/2000/svg">
			<defs><linearGradient id="lcg" x1="0" y1="0" x2="1" y2="1">
				<stop offset="0" stop-color="#2ee0b0"/><stop offset="1" stop-color="#1f6fff"/></linearGradient></defs>
			<path d="M27 3l20 7v13c0 12-8 21-20 25C15 44 7 35 7 23V10z" fill="url(#lcg)" stroke="#0a2436" stroke-width="1.5"/>
			<circle cx="27" cy="22" r="8" fill="#fff" opacity="0.95"/>
			<path d="M23 22l3 3 6-6" fill="none" stroke="#156a3a" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"/>
			<rect x="21" y="31" width="12" height="9" rx="2" fill="#fff" opacity="0.95"/>
			<path d="M24 31v-2a3 3 0 0 1 6 0v2" fill="none" stroke="#fff" stroke-width="2"/>
			<circle cx="27" cy="35.5" r="1.6" fill="#156a3a"/>
		</svg>
		<div>
			<h1>LocalCA</h1>
			<div class="lc-sub">Autoridad de Certificacion + Let's Encrypt &middot; for Entware Add-ons</div>
		</div>
	</div>
	<div class="lc-sys">
		<div id="lc_model">&nbsp;</div>
		<div>Actualizado: <b id="lc_time">&nbsp;</b></div>
		<div id="lc_live" style="margin-top:3px"><span class="lc-dot" style="background:#9aa5ab"></span>conectando...</div>
	</div>
</div>
<div class="lc-sig">by DIAZGZA</div>

<div class="lc-bar">
	<button type="button" class="lc-btn p" onclick="lc_issueServer();">+ Cert servidor</button>
	<button type="button" class="lc-btn p" onclick="lc_issueClient();">+ Cert cliente (.p12)</button>
	<button type="button" class="lc-btn p" onclick="lc_issueLE();">+ Let's Encrypt</button>
	<span style="margin-left:auto"></span>
	<span id="lc_ver" style="color:#cfe0ff">&nbsp;</span>
	<button type="button" class="lc-btn" onclick="lc_checkupdate();">&#8635; Buscar actualizaciones</button>
</div>

<div class="lc-cards">
	<div class="lc-card"><h3>CA raiz</h3><div id="lc_ca"></div></div>
	<div class="lc-card"><h3>Let's Encrypt (DNS-01)</h3><div id="lc_acme"></div></div>
	<div class="lc-card"><h3>Proxy</h3><div id="lc_proxy"></div></div>
</div>

<div class="lc-note">
	<b>Credenciales DNS y seguridad:</b> por seguridad las claves de API del proveedor DNS y la clave privada de la CA <b>solo</b> se guardan en el router (permisos 600) y no se muestran aqui.
	Configura el DNS por SSH: <code>LocalCA acmedns dns_dynu &lt;ClientId&gt; &lt;Secret&gt;</code>.
	La contrasena de un <code>.p12</code> de cliente: <code>LocalCA p12pass &lt;nombre&gt;</code>.
</div>

<div class="lc-sec">
	<h2>Certificados emitidos</h2>
	<table class="lc-tbl">
		<thead><tr><th>Nombre (CN)</th><th style="width:90px">Tipo</th><th style="width:170px">Caduca</th><th style="width:90px">Estado</th><th style="width:180px">Acciones</th></tr></thead>
		<tbody id="lc_certs"></tbody>
	</table>
</div>

<div class="lc-sec">
	<h2>DNS local (split-horizon) &mdash; <span id="lc_dom2" style="font:12px Consolas,monospace;color:#2ee0b0"></span> <button type="button" class="lc-btn" style="float:right;font-size:12px" onclick="lc_refresh();">&#8635; Actualizar</button></h2>
	<div style="font:11px Arial;color:#cfe0ff;margin-bottom:8px">
		Dispositivos en linea (como la ventana DHCP). Edita el <b>hostname</b> y pulsa <b>Aplicar</b> para que ese nombre resuelva a la IP de la LAN dentro de casa:
		crea <code style="font-family:Consolas,monospace;color:#ffe58a">address=/host<span id="lc_dom1"></span>/IP</code>. Asi el comodin Let's Encrypt vale tambien en tu red.
	</div>
	<table class="lc-tbl">
		<thead><tr><th>Hostname (editable)</th><th style="width:150px">Dominio</th><th style="width:130px">IP</th><th style="width:190px">Accion</th></tr></thead>
		<tbody id="lc_dnsbody"></tbody>
	</table>
	<div style="margin-top:12px;padding:10px 12px;border:1px solid #2b3b52;border-radius:8px;background:#0e1b2e">
		<b style="color:#2ee0b0">Comodin split-horizon</b>
		<span style="color:#cfe0ff;font:11px Arial">&mdash; manda <code style="font-family:Consolas,monospace;color:#ffe58a">*<span id="lc_dom3"></span></code> al proxy dentro de casa (con Caddy en el router, su propia IP), con un solo certificado Let's Encrypt.</span>
		<div style="margin-top:8px">
			IP del proxy (el router si usas Caddy): <input class="lc-in" id="lc_wip" style="width:150px" placeholder="IP del router">
			<button type="button" class="lc-btn p" onclick="lc_dnswild();">Activar comodin</button>
			<button type="button" class="lc-btn d" onclick="lc_dnswildoff();">Quitar</button>
			<span id="lc_wstat" style="margin-left:8px"></span>
		</div>
	</div>
</div>

<div class="lc-sec">
	<h2>Proxy inverso (Caddy) &mdash; <span id="lc_cdstat"></span></h2>
	<div style="font:11px Arial;color:#cfe0ff;margin-bottom:8px">
		El router recibe en <b>:443</b> (dentro y fuera de casa) con el certificado comodin y reenvia cada host a su backend. Opcional: <b>protege un host con usuario/contrasena</b> (Basic Auth; en el router solo se guarda el hash, nunca la contrasena).
	</div>
	<table class="lc-tbl">
		<thead><tr><th>Host</th><th style="width:170px">Backend (ip:puerto)</th><th style="width:120px">Esquema</th><th style="width:130px">Proteccion</th><th style="width:220px">Acciones</th></tr></thead>
		<tbody id="lc_cdbody"></tbody>
	</table>
	<div style="margin-top:12px;padding:10px 12px;border:1px solid #2b3b52;border-radius:8px;background:#0e1b2e">
		<b style="color:#2ee0b0">Anadir / editar ruta</b>
		<div style="margin-top:8px;display:flex;gap:8px;align-items:center;flex-wrap:wrap">
			<input class="lc-in" id="lc_cdhost" style="width:100px" placeholder="host (ha, o @)">
			<span style="color:#9fb3c8;font:12px Consolas,monospace">.</span>
				<input class="lc-in" id="lc_cddomain" list="lc_cddoms" style="width:150px" placeholder="dominio"><datalist id="lc_cddoms"></datalist>
			<span style="color:#9fb3c8">&rarr;</span>
			<input class="lc-in" id="lc_cdback" style="width:160px" placeholder="192.168.0.50:8123">
			<select class="lc-in" id="lc_cdscheme" style="width:160px">
				<option value="http">http</option>
				<option value="https">https</option>
				<option value="https-noverify">https (sin verificar)</option>
			</select>
			<button type="button" class="lc-btn p" id="lc_cdaddbtn" onclick="lc_caddyadd();">Anadir</button>
		</div>
	</div>
</div>

<div class="lc-sec">
	<h2>Copia de seguridad y restauracion</h2>
	<div style="font:11px Arial;color:#cfe0ff;margin-bottom:8px">
		Guarda/recupera toda la configuracion de LocalCA + Caddy: CA (clave privada), certificados, cuenta y certificados de Let's Encrypt, credenciales DNS, rutas y Basic Auth, dominio y DNS local. <b style="color:#ffb86b">La copia contiene claves privadas</b>: se guarda en el router (600); sacala por SCP desde <span style="font:12px Consolas,monospace">/jffs/addons/LocalCA.d/backups/</span> y guardala en lugar seguro.
	</div>
	<button type="button" class="lc-btn p" onclick="lc_backup();">Crear copia de seguridad</button>
	<table class="lc-tbl" style="margin-top:10px">
		<thead><tr><th>Fichero</th><th style="width:90px">Tamano</th><th style="width:140px">Accion</th></tr></thead>
		<tbody id="lc_bkbody"></tbody>
	</table>
</div>

</div>
</td>
</tr>
</table>
</td>
</tr>
</table>
</td>
</tr>
</table>
</form>
<div id="footer"></div>
</body>
</html>
