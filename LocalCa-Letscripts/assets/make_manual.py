# -*- coding: utf-8 -*-
"""Generador del Manual de LocalCA (es) en PDF. reportlab Platypus.
Uso:  python make_manual.py [salida.pdf]
"""
import sys, os
from reportlab.lib.pagesizes import A4
from reportlab.lib.units import mm
from reportlab.lib import colors
from reportlab.lib.styles import getSampleStyleSheet, ParagraphStyle
from reportlab.lib.enums import TA_CENTER, TA_LEFT
from reportlab.platypus import (SimpleDocTemplate, Paragraph, Spacer, Table, TableStyle,
                                PageBreak, Image, HRFlowable, KeepTogether)

VERSION = "v0.4.4"
FECHA = "Diciembre 2026"
REPO = "github.com/DIAZGZA/asus_scripts-rmel \u00b7 LocalCa-Letscripts"
ASSETS = os.path.join(os.path.dirname(os.path.abspath(__file__)), "assets")
OUT = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), "Manual-LocalCA-es.pdf")

# ---- Paleta ----
C_DARK = colors.HexColor("#0a2436")
C_TEAL = colors.HexColor("#156a52")
C_ACCENT = colors.HexColor("#1f6fff")
C_GREEN = colors.HexColor("#156a3a")
C_GREENL = colors.HexColor("#2ecc71")
C_PANEL = colors.HexColor("#4D595D")
C_PANELH = colors.HexColor("#2F3A3E")
C_BOXBG = colors.HexColor("#eef4f8")
C_BOXBD = colors.HexColor("#cdd9e2")
C_CODEBG = colors.HexColor("#0e1b2e")
C_NOTEBG = colors.HexColor("#fff7e0")
C_NOTEBD = colors.HexColor("#ffd21f")
C_PURPLE = colors.HexColor("#8e44ad")
C_GREY = colors.HexColor("#6b7a82")

ss = getSampleStyleSheet()
H1 = ParagraphStyle("H1", parent=ss["Heading1"], fontName="Helvetica-Bold", fontSize=16,
                    textColor=C_DARK, spaceBefore=6, spaceAfter=8, leading=20)
H2 = ParagraphStyle("H2", parent=ss["Heading2"], fontName="Helvetica-Bold", fontSize=12.5,
                    textColor=C_TEAL, spaceBefore=10, spaceAfter=4, leading=15)
BODY = ParagraphStyle("BODY", parent=ss["BodyText"], fontName="Helvetica", fontSize=10,
                      textColor=colors.HexColor("#1c2b33"), leading=14, spaceAfter=5, alignment=TA_LEFT)
BUL = ParagraphStyle("BUL", parent=BODY, leftIndent=12, bulletIndent=2, spaceAfter=3)
CODE = ParagraphStyle("CODE", parent=BODY, fontName="Courier", fontSize=8.8, textColor=colors.white,
                      leading=12, leftIndent=2, rightIndent=2)
CODECMT = ParagraphStyle("CODECMT", parent=CODE, textColor=colors.HexColor("#8fd3ff"))
NOTE = ParagraphStyle("NOTE", parent=BODY, fontSize=9, textColor=colors.HexColor("#5b4a10"), leading=12, spaceAfter=0)
CELL = ParagraphStyle("CELL", parent=BODY, fontSize=9, leading=12, spaceAfter=0)
CELLB = ParagraphStyle("CELLB", parent=CELL, fontName="Helvetica-Bold")
CELLC = ParagraphStyle("CELLC", parent=CELL, fontName="Courier", fontSize=8.3, textColor=C_DARK)
CELLW = ParagraphStyle("CELLW", parent=CELL, textColor=colors.white)
CELLWB = ParagraphStyle("CELLWB", parent=CELLW, fontName="Helvetica-Bold")
TITLE = ParagraphStyle("TITLE", parent=H1, fontSize=24, alignment=TA_CENTER, textColor=C_DARK, leading=28)
SUB = ParagraphStyle("SUB", parent=BODY, fontSize=12, alignment=TA_CENTER, textColor=C_TEAL, leading=16)
SMALLC = ParagraphStyle("SMALLC", parent=BODY, fontSize=9, alignment=TA_CENTER, textColor=C_GREY)
CAP = ParagraphStyle("CAP", parent=BODY, fontSize=8.5, alignment=TA_CENTER, textColor=C_GREY, spaceBefore=3, spaceAfter=8)

story = []

def H(num, title): story.append(Paragraph(f"{num}. {title}", H1))
def Sub(t): story.append(Paragraph(t, H2))
def P(t): story.append(Paragraph(t, BODY))
def B(t): story.append(Paragraph(f"\u2022&nbsp;&nbsp;{t}", BUL))
def Sp(h=6): story.append(Spacer(1, h))

def Code(lines, comments=None):
    """Bloque de codigo oscuro. lines: lista de str."""
    rows = [[Paragraph(l.replace("&","&amp;").replace("<","&lt;").replace(">","&gt;"), CODE)] for l in lines]
    t = Table(rows, colWidths=[165*mm])
    t.setStyle(TableStyle([
        ("BACKGROUND",(0,0),(-1,-1),C_CODEBG),
        ("TOPPADDING",(0,0),(-1,-1),2),("BOTTOMPADDING",(0,0),(-1,-1),2),
        ("LEFTPADDING",(0,0),(-1,-1),8),("RIGHTPADDING",(0,0),(-1,-1),8),
        ("ROUNDEDCORNERS",[5,5,5,5]),
    ]))
    story.append(t); Sp(6)

def Note(t):
    tb = Table([[Paragraph("\u26a0", ParagraphStyle("i",parent=NOTE,fontSize=12)),
                 Paragraph(t, NOTE)]], colWidths=[8*mm, 157*mm])
    tb.setStyle(TableStyle([
        ("BACKGROUND",(0,0),(-1,-1),C_NOTEBG),
        ("LINEBEFORE",(0,0),(0,-1),3,C_NOTEBD),
        ("VALIGN",(0,0),(-1,-1),"TOP"),
        ("TOPPADDING",(0,0),(-1,-1),6),("BOTTOMPADDING",(0,0),(-1,-1),6),
        ("LEFTPADDING",(0,0),(0,-1),6),("RIGHTPADDING",(0,0),(-1,-1),8),
    ]))
    story.append(tb); Sp(6)

def Tbl(header, rows, widths, code_col=None):
    data = [[Paragraph(h, CELLWB) for h in header]]
    for r in rows:
        cells = []
        for i, c in enumerate(r):
            stl = CELLC if (code_col is not None and i in code_col) else CELL
            cells.append(Paragraph(c, stl))
        data.append(cells)
    t = Table(data, colWidths=widths, repeatRows=1)
    style = [
        ("BACKGROUND",(0,0),(-1,0),C_PANELH),
        ("VALIGN",(0,0),(-1,-1),"TOP"),
        ("TOPPADDING",(0,0),(-1,-1),5),("BOTTOMPADDING",(0,0),(-1,-1),5),
        ("LEFTPADDING",(0,0),(-1,-1),6),("RIGHTPADDING",(0,0),(-1,-1),6),
        ("LINEBELOW",(0,0),(-1,-1),0.5,C_BOXBD),
        ("LINEAFTER",(0,0),(-2,-1),0.5,C_BOXBD),
        ("BOX",(0,0),(-1,-1),0.6,C_BOXBD),
    ]
    for ri in range(1, len(data)):
        if ri % 2 == 0:
            style.append(("BACKGROUND",(0,ri),(-1,ri),colors.HexColor("#f4f8fb")))
    t.setStyle(TableStyle(style))
    story.append(t); Sp(6)

def boxrow(items, widths, bg=C_PANEL, fg=True):
    """Fila de cajas de colores (diagrama simple). items: lista de (titulo, sub)."""
    cells = []
    for (title, sub) in items:
        inner = Paragraph(title, CELLWB if fg else CELLB)
        subp = Paragraph(sub, CELLW if fg else CELL)
        c = Table([[inner],[subp]], colWidths=[widths[0]-4])
        c.setStyle(TableStyle([("ALIGN",(0,0),(-1,-1),"CENTER"),("TOPPADDING",(0,0),(-1,-1),1),("BOTTOMPADDING",(0,0),(-1,-1),1)]))
        cells.append(c)
    t = Table([cells], colWidths=widths)
    t.setStyle(TableStyle([
        ("BACKGROUND",(0,0),(-1,-1),bg),
        ("VALIGN",(0,0),(-1,-1),"MIDDLE"),
        ("TOPPADDING",(0,0),(-1,-1),8),("BOTTOMPADDING",(0,0),(-1,-1),8),
        ("INNERGRID",(0,0),(-1,-1),2,colors.white),
        ("ROUNDEDCORNERS",[6,6,6,6]),
    ]))
    story.append(t); Sp(4)

def Fig(name, cap, width=165):
    """Inserta una maqueta del panel (assets/manual-img/) con pie de figura."""
    p = os.path.join(ASSETS, "manual-img", name)
    if not os.path.exists(p):
        return
    try:
        from PIL import Image as PILImage
        iw, ih = PILImage.open(p).size
        w = width*mm; h = w*ih/iw
        story.append(Spacer(1, 2))
        story.append(Image(p, width=w, height=h, hAlign="CENTER"))
        story.append(Paragraph(cap, CAP))
    except Exception:
        pass

def Steps(items, accent=C_ACCENT):
    """Lista de pasos numerados en cajitas."""
    for i, it in enumerate(items, 1):
        num = Table([[Paragraph(str(i), ParagraphStyle('n', parent=CELLWB, alignment=TA_CENTER, fontSize=11))]],
                    colWidths=[7*mm], rowHeights=[7*mm])
        num.setStyle(TableStyle([("BACKGROUND",(0,0),(-1,-1),accent),("VALIGN",(0,0),(-1,-1),"MIDDLE"),
                                 ("ALIGN",(0,0),(-1,-1),"CENTER"),("ROUNDEDCORNERS",[3,3,3,3]),
                                 ("TOPPADDING",(0,0),(-1,-1),0),("BOTTOMPADDING",(0,0),(-1,-1),0)]))
        row = Table([[num, Paragraph(it, BODY)]], colWidths=[9*mm, 156*mm])
        row.setStyle(TableStyle([("VALIGN",(0,0),(-1,-1),"TOP"),("TOPPADDING",(0,0),(-1,-1),1),
                                 ("BOTTOMPADDING",(0,0),(-1,-1),3),("LEFTPADDING",(0,0),(0,-1),0)]))
        story.append(row)
    Sp(4)

# ========================= PORTADA =========================
logo = os.path.join(ASSETS, "logo-panel.png")
Sp(30)
if os.path.exists(logo):
    try:
        from PIL import Image as PILImage
        iw, ih = PILImage.open(logo).size
        w = 70*mm; h = w*ih/iw
        story.append(Image(logo, width=w, height=h, hAlign="CENTER")); Sp(14)
    except Exception:
        pass
story.append(Paragraph("Manual avanzado", TITLE)); Sp(2)
story.append(Paragraph("instalaci\u00f3n, uso y procesos con im\u00e1genes", SUB)); Sp(8)
story.append(Paragraph("Autoridad de Certificaci\u00f3n local + Let's Encrypt (DNS-01) + proxy inverso Caddy<br/>para routers ASUSWRT-Merlin", SUB)); Sp(16)
story.append(Paragraph(f"Versi\u00f3n {VERSION} \u00b7 {FECHA} \u00b7 by DIAZGZA", SMALLC)); Sp(2)
story.append(Paragraph(REPO, SMALLC))
story.append(PageBreak())

# ========================= 1 =========================
H(1, "\u00bfQu\u00e9 es LocalCA?")
P("LocalCA convierte tu router ASUS en una <b>autoridad de certificaci\u00f3n local</b>, en un <b>cliente de Let's Encrypt</b> y, desde la v0.3.0, en un <b>proxy inverso propio</b> (Caddy). As\u00ed el router emite, renueva, despliega y <b>publica</b> tus servicios con HTTPS, sin depender de otros equipos.")
Sub("Los tres tipos de certificado que gestiona")
boxrow([("Cliente mTLS (.p12)","firma: CA local"),
        ("Servidor interno","HTTPS \u00b7 firma: CA local"),
        ("Let's Encrypt","*.dominio \u00b7 firma p\u00fablica")],
       [55*mm,55*mm,55*mm], bg=C_TEAL)
story.append(Paragraph("Cliente, servidor interno y p\u00fablico (comod\u00edn) conviven en el proxy por SNI.", CAP))
B("<b>Cliente (mTLS):</b> identifica dispositivos o personas con un fichero <b>.p12</b> (iPhone, port\u00e1til\u2026). Lo firma tu CA local.")
B("<b>Servidor interno:</b> HTTPS para servicios de tu LAN, firmado por tu CA. Admite <b>IPs privadas</b> y nombres internos en el SAN.")
B("<b>Let's Encrypt p\u00fablico:</b> certificados de confianza mundial (incluido el <b>comod\u00edn</b> <font face='Courier'>*.tudominio</font>) sin abrir puertos, con el reto <b>DNS-01</b>.")
Sp(2)
P("Y con el <b>proxy inverso Caddy</b> integrado, el propio router recibe en el <b>:443</b> (dentro y fuera de casa) y reenv\u00eda cada host a su servicio, usando el comod\u00edn de Let's Encrypt y, si quieres, pidiendo <b>usuario y contrase\u00f1a</b> por host.")

# ========================= 2 =========================
H(2, "Requisitos previos")
B("Router ASUS con firmware <b>ASUSWRT-Merlin</b> (compatible con SDN / WiFi7).")
B("<b>Entware</b> montado en un USB (lo usan acme.sh y Caddy).")
B("Acceso <b>SSH</b> al router (Administraci\u00f3n \u2192 Sistema; habilita SSH solo en la LAN).")
B("Para <b>Let's Encrypt</b>: un dominio cuyo DNS gestione un proveedor con API (por defecto <b>Dynu</b>).")
B("Para el <b>proxy</b>: Caddy se instala desde el propio panel con un bot\u00f3n (binario est\u00e1tico oficial).")

# ========================= 3 =========================
H(3, "Instalaci\u00f3n paso a paso")
boxrow([("1","SSH al router"),("2","Pega el one-liner"),("3","Abre la pesta\u00f1a LocalCA")],
       [55*mm,55*mm,55*mm], bg=C_ACCENT)
P("<b>Pasos 1-2.</b> Conecta por SSH al router y pega esta \u00fanica l\u00ednea:")
Code(['/usr/sbin/curl -fsL "https://raw.githubusercontent.com/DIAZGZA/asus_scripts-rmel/main\\',
      '/LocalCa-Letscripts/LocalCA" -o /jffs/scripts/LocalCA \\',
      '  && chmod 0755 /jffs/scripts/LocalCA && /jffs/scripts/LocalCA install'])
P("El instalador descarga acme.sh, crea la CA ra\u00edz, deja el backend de proxy en <font face='Courier'>none</font>, programa la renovaci\u00f3n autom\u00e1tica y monta la pesta\u00f1a en la web del router.")
P("<b>Paso 3.</b> Abre la interfaz web del router y entra en la pesta\u00f1a <b>LocalCA</b> (aparece junto a \u201cRed de invitados\u201d).")
Note("LocalCA no interfiere con el DDNS del router: el DDNS actualiza el registro A (tu IP p\u00fablica) y LocalCA solo crea un registro TXT temporal durante la emisi\u00f3n. Son cosas distintas.")

# ========================= 4 =========================
H(4, "Backends de proxy: d\u00f3nde se despliegan los certificados")
P("Eliges d\u00f3nde se colocan los certificados al emitir/renovar. Puedes cambiarlo cuando quieras.")
boxrow([("Caddy","en el router (recomendado)"),("NPM","Nginx Proxy Manager"),("none","ninguno")],
       [55*mm,55*mm,55*mm], bg=C_PANEL)
Tbl(["Backend","Cu\u00e1ndo usarlo","Comando"],
    [["caddy","Publicas servicios HTTPS <b>desde el propio router</b> (recomendado).","LocalCA proxybackend caddy"],
     ["npm","Usas Nginx Proxy Manager (p. ej. en Home Assistant).","LocalCA proxybackend npm"],
     ["none","Solo quieres generar y guardar los certificados.","LocalCA proxybackend none"]],
    [22*mm, 95*mm, 48*mm], code_col=[2])
Sub("Proveedor DNS (para Let's Encrypt)")
P("Por defecto <b>Dynu</b>. acme.sh soporta ~150 proveedores; se selecciona al guardar las credenciales. Las credenciales se introducen <b>por SSH</b> y nunca se piden en el panel.")

# ========================= 5 =========================
H(5, "CA local y Let's Encrypt: c\u00f3mo conviven")
P("Un certificado lo firma una sola entidad, y las CA p\u00fablicas <b>no</b> pueden incluir IPs privadas ni nombres internos (.local) en el SAN. Por eso cada tipo cubre un terreno y conviven en el proxy por <b>SNI</b>.")
Tbl(["Para\u2026","Usa\u2026","El SAN puede llevar"],
    [["Nombres p\u00fablicos (TV, m\u00f3viles, invitados)","Let's Encrypt comod\u00edn","solo nombres p\u00fablicos"],
     ["Acceso por IP o nombre interno","CA local","IPs privadas + .local"],
     ["Identificar clientes (mTLS)","CA local","\u2014"]],
    [70*mm, 50*mm, 45*mm])
Sub("El truco: DNS partido (split-horizon)")
P("Si tu DNS interno resuelve <font face='Courier'>nas.tudominio</font> a la IP de la LAN, el mismo <b>comod\u00edn de Let's Encrypt vale dentro y fuera de casa</b>, con confianza autom\u00e1tica en todos los dispositivos y <b>sin instalar tu CA ra\u00edz</b>. Solo necesitas la CA local para IPs crudas, nombres .local y clientes mTLS.")
P("Un certificado de la CA local s\u00ed puede combinar varios nombres en un \u00fanico SAN:")
Code(['LocalCA server nas "*.tudominio.com,192.168.1.10,nas.local"'])

# ========================= 6 =========================
H(6, "El panel paso a paso")
P("Todo LocalCA se gestiona desde una pesta\u00f1a en la web del router. Este es el mapa de sus zonas (los n\u00fameros se corresponden con la lista de abajo):")
Fig("01_overview.png", "Mapa del panel LocalCA. Las im\u00e1genes de este manual son maquetas con datos de ejemplo (tudominio.com, 192.168.1.x).")
B("<b>1 &middot; Barra superior:</b> emitir certificado de <b>servidor</b>, de <b>cliente (.p12)</b>, de <b>Let's Encrypt</b>, y buscar actualizaciones.")
B("<b>2 &middot; Tarjeta CA ra\u00edz:</b> estado de la CA y <b>descarga del certificado ra\u00edz (.crt)</b> para instalarlo en tus equipos.")
B("<b>3 &middot; Tarjeta Let's Encrypt:</b> si acme.sh est\u00e1 instalado, proveedor DNS y si las credenciales est\u00e1n configuradas.")
B("<b>4 &middot; Tarjeta Proxy:</b> backend actual y bot\u00f3n para cambiarlo.")
B("<b>5 &middot; Tabla de certificados:</b> todos los certificados con su tipo, caducidad, estado y acciones (<b>revocar</b> / <b>desplegar</b>).")
B("<b>6 &middot; DNS local (split-horizon):</b> tabla con los dispositivos en l\u00ednea; edita el <b>hostname</b> y pulsa <b>Aplicar</b> para que ese nombre resuelva a su IP de la LAN. Bot\u00f3n <b>Activar comod\u00edn</b> para mandar <font face='Courier'>*.tudominio</font> al proxy dentro de casa.")
B("<b>7 &middot; Proxy inverso (Caddy):</b> gestiona las rutas host \u2192 backend, la protecci\u00f3n por host y la instalaci\u00f3n de Caddy (secci\u00f3n 8).")
B("<b>8 &middot; Copia de seguridad:</b> crear y restaurar una copia completa en un \u00fanico <font face='Courier'>.tar.gz</font>.")

# ========================= 7 =========================
H(7, "Crear y generar certificados")
P("Las tres acciones de la <b>barra superior</b> crean los tres tipos de certificado. A continuaci\u00f3n, cada proceso paso a paso (panel y equivalente por SSH).")
Fig("02_issue.png", "Formularios de emisi\u00f3n: certificado de servidor, de cliente (.p12) y comandos de Let's Encrypt.")
Sub("7.1  Servidor interno (firmado por tu CA local)")
Steps(["Pulsa <b>+ Cert servidor</b> en la barra superior.",
       "Escribe el <b>nombre (CN)</b>, p. ej. <font face='Courier'>ha.tudominio.com</font>.",
       "Opcional: a\u00f1ade los <b>SAN</b> separados por coma \u2014 comod\u00edn, <b>IP privada</b> o nombre <b>.local</b> (lo que una CA p\u00fablica no permite).",
       "Pulsa <b>Emitir servidor</b>. El certificado aparece en la tabla (secci\u00f3n 7.4)."])
P("Equivalente por SSH:")
Code(['LocalCA server ha.tudominio.com "*.tudominio.com,192.168.1.10,nas.local"'])
Sub("7.2  Cliente (mTLS, fichero .p12)")
Steps(["Pulsa <b>+ Cert cliente (.p12)</b> y dale un nombre (p. ej. <font face='Courier'>iPhone-DIAZGZA</font>).",
       "Se genera un <font face='Courier'>.p12</font> con una <b>contrase\u00f1a aleatoria</b>.",
       "Consulta esa contrase\u00f1a con <font face='Courier'>LocalCA p12pass &lt;nombre&gt;</font> para poder importarlo en el dispositivo (secci\u00f3n 9.3)."])
Code(['LocalCA client iPhone-DIAZGZA','LocalCA p12pass iPhone-DIAZGZA   # muestra la contrase\u00f1a del .p12'])
Sub("7.3  Let's Encrypt comod\u00edn (DNS-01, con Dynu)")
Steps(["Guarda las credenciales de la <b>API del DNS</b> (Dynu) <b>por SSH</b>, nunca en el panel.",
       "Emite el comod\u00edn; acme.sh crea un TXT temporal <font face='Courier'>_acme-challenge</font> y lo valida (no abre puertos).",
       "El certificado se despliega solo al proxy y se renueva autom\u00e1ticamente (ARI)."])
Code(['LocalCA acmedns dns_dynu TU_CLIENT_ID TU_SECRET','LocalCA acmeissue tudominio.com "*.tudominio.com"'])
Note("Las claves de API de Dynu (OAuth2) son distintas de las del DDNS del router. Se guardan solo en el router con permisos 600. La validaci\u00f3n DNS-01 crea un TXT _acme-challenge temporal; no abre puertos.")
Sub("7.4  Tabla de certificados: revocar y DESPLEGAR")
P("Cada certificado emitido aparece en la tabla con su tipo, caducidad y estado. Dos acciones:")
Fig("03_certs.png", "Tabla de certificados con las acciones Revocar y Desplegar.")
B("<b>Revocar:</b> anula el certificado y regenera la <b>CRL</b> (lista de revocados).")
B("<b>Desplegar:</b> copia ese certificado al <b>proxy (Caddy)</b> y lo recarga, para que empiece a servirlo. Los comodines de Let's Encrypt se despliegan <b>solos</b> al emitir/renovar; el bot\u00f3n es para hacerlo a mano o re-desplegar un cert de la CA local. Por SSH: <font face='Courier'>LocalCA deploy &lt;dominio&gt;</font>.")

# ========================= 8 (NUEVO) =========================
H(8, "Proxy inverso con Caddy (publicar tus servicios)")
P("Con Caddy, <b>el propio router</b> recibe las peticiones HTTPS en el <b>:443</b> y las reparte a cada servicio seg\u00fan el nombre (host), usando tu <b>comod\u00edn de Let's Encrypt</b>. Todo se gestiona desde la secci\u00f3n <b>Proxy inverso (Caddy)</b> del panel.")
Sub("8.1  Instalar Caddy")
P("Si Caddy no est\u00e1 presente, el panel muestra el bot\u00f3n <b>Instalar Caddy</b>. Descarga el binario est\u00e1tico oficial, crea el servicio de arranque, abre el <b>:443</b> en el firewall y lo deja corriendo (y arrancando en cada reinicio). Tambi\u00e9n por SSH:")
Code(['LocalCA caddyinstall'])
Sub("8.2  A\u00f1adir, editar y quitar rutas (redirigir host \u2192 backend)")
P("Una <b>ruta</b> dice a Caddy: \u201ccuando llegue una petici\u00f3n para este <b>nombre</b>, reenv\u00edala a este <b>servicio</b>\u201d. Proceso para a\u00f1adir una:")
Fig("04_caddy.png", "Formulario \u00abA\u00f1adir / editar ruta\u00bb y la tabla de rutas con Editar / Proteger / Quitar.")
Steps(["<b>host</b>: el subdominio (p. ej. <font face='Courier'>ha</font>). Usa <font face='Courier'>@</font> para el dominio ra\u00edz (apex).",
       "<b>dominio</b>: se autocompleta con los que ya conoces; cada dominio usa su propio certificado (multi-dominio).",
       "<b>backend</b> <font face='Courier'>ip:puerto</font>: a d\u00f3nde reenviar (p. ej. <font face='Courier'>192.168.1.20:8123</font>).",
       "<b>esquema</b>: c\u00f3mo habla ese servicio (ver tabla).",
       "Pulsa <b>Aplicar ruta</b>: LocalCA genera y <b>valida</b> el <font face='Courier'>Caddyfile</font> y recarga Caddy solo."])
P("El bot\u00f3n <b>Editar</b> de cada fila precarga el formulario; <b>Quitar</b> elimina la ruta.")
Tbl(["Esquema","Cu\u00e1ndo","Ejemplo de backend"],
    [["http","El servicio habla HTTP en claro.","192.168.1.20:8080"],
     ["https","El servicio habla HTTPS con un certificado v\u00e1lido.","192.168.1.20:443"],
     ["https (sin verificar)","El servicio habla HTTPS con certificado propio/autofirmado (p. ej. <b>Home Assistant</b> en 8123).","192.168.1.20:8123"]],
    [38*mm, 82*mm, 45*mm], code_col=[2])
P("Puedes publicar en <b>varios dominios</b>: en el formulario, adem\u00e1s del host, indica el <b>dominio</b> (se autocompleta con los que ya conoces); cada dominio usa su propio certificado. Usa <b>@</b> como host para publicar el <b>dominio ra\u00edz</b> (el propio <font face='Courier'>dominio.com</font>). Si lo dejas en el dominio base, se comporta como siempre. Por SSH el equivalente es:")
Code(['LocalCA caddyadd ha 192.168.1.20:8123 https-noverify       # ha.tudominio.com',
      'LocalCA caddyadd nas 192.168.1.30:5000 http',
      'LocalCA caddyadd @ 192.168.1.20:8124 https-noverify tudominio.net   # apex .net',
      'LocalCA caddydel nas'])
Sub("8.3  Proteger un host con usuario y contrase\u00f1a (Basic Auth)")
P("El bot\u00f3n <b>Proteger</b> de cada fila a\u00f1ade una <b>contrase\u00f1a</b> a ese host: Caddy pedir\u00e1 usuario y contrase\u00f1a antes de dejar pasar. \u00datil para servicios que <b>no</b> tienen login propio. La contrase\u00f1a se convierte a <b>hash bcrypt</b> y en el router <b>solo se guarda el hash</b>, nunca el texto. <b>Quitar clave</b> la retira. Por SSH:")
Code(['LocalCA caddyauth nas usuario MiClaveSegura   # protege nas.tudominio',
      'LocalCA caddyauthoff nas                        # quita la protecci\u00f3n'])
Sub("8.4  Acceso desde fuera de casa")
P("Como Caddy escucha en el <b>:443</b> del router (abierto por <font face='Courier'>caddyinstall</font>), tus hosts son accesibles <b>tambi\u00e9n desde internet</b> con el mismo certificado v\u00e1lido. Aseg\u00farate de proteger con login (propio o Basic Auth) cualquier servicio que expongas.")
Note("Reenv\u00edo de puertos: si antes publicabas con otro equipo (p. ej. NPM), retira el antiguo reenv\u00edo del :443 para que el :443 externo llegue al router/Caddy.")
Note("<b>Importante \u2014 para APLICAR cambios usa el :8443.</b> El panel de LocalCA forma parte del administrador del router. Si entras al admin <b>a trav\u00e9s del proxy (443)</b> podr\u00e1s <b>leer</b>, pero al pulsar <b>Aplicar</b> el router <b>cerrar\u00e1 la sesi\u00f3n</b> y te llevar\u00e1 al login (es la protecci\u00f3n anti-CSRF del firmware ASUS, no un fallo). Para aplicar cambios entra <b>directo por el :8443</b> del router (<font face='Courier'>https://IP-DEL-ROUTER:8443</font>) en la red local o por VPN. Por seguridad, lo recomendable es <b>no publicar</b> el administrador del router en internet.")
Sub("8.5  Copia de seguridad y restauraci\u00f3n")
P("La secci\u00f3n <b>Copia de seguridad</b> del panel (botones <b>Crear copia</b> y <b>Restaurar</b>, o <font face='Courier'>LocalCA backup</font> / <font face='Courier'>restore</font>) guarda en un \u00fanico <font face='Courier'>.tar.gz</font> <b>toda</b> la configuraci\u00f3n: la CA (clave privada), los certificados, la cuenta y certificados de Let's Encrypt, las credenciales DNS, las rutas y el Basic Auth de Caddy, el dominio y el DNS local. La copia se guarda en <font face='Courier'>/jffs/addons/LocalCA.d/backups/</font> con permisos <b>600</b>.")
Fig("06_backup.png", "Secci\u00f3n de copia de seguridad: crear una copia y restaurar una anterior.")
Note("La copia <b>contiene claves privadas</b>: s\u00e1cala por SCP y gu\u00e1rdala en lugar seguro; nunca la subas a internet. El panel no la descarga por web a prop\u00f3sito.")

Sub("8.6  DNS local (split-horizon): el comod\u00edn vale dentro de casa")
P("Para que una URL p\u00fablica (con el comod\u00edn de Let's Encrypt) funcione <b>igual dentro de casa</b> sin salir a internet, el router resuelve ese nombre a la IP de la LAN. Proceso:")
Fig("05_dns.png", "DNS local: tabla de dispositivos (hostname editable) y el comod\u00edn split-horizon.")
Steps(["En la tabla de dispositivos, escribe el <b>hostname</b> en la fila de la IP que quieras (como la ventana DHCP).",
       "Pulsa <b>Aplicar</b>: crea <font face='Courier'>address=/nombre.dominio/IP</font> en el DNS del router y lo recarga.",
       "Opcional \u2014 <b>comod\u00edn</b>: pon la <b>IP del router</b> (si usas Caddy) y pulsa <b>Activar comod\u00edn</b>; as\u00ed <font face='Courier'>*.tudominio</font> entero apunta al proxy dentro de casa."])
Note("El campo \u00abIP del proxy\u00bb se autorrellena con la IP del router. Con Caddy en el router, ese es el destino correcto (no otro equipo de la red). Por SSH: LocalCA dnsadd/dnsdel/dnswildcard/setdomain.")

# ========================= 9 (NUEVO) =========================
H(9, "Confiar la CA ra\u00edz y los certificados de cliente en tus equipos")
P("Para los servicios que uses por el <b>comod\u00edn de Let's Encrypt</b> (con split-horizon) <b>no hace falta instalar nada</b>: ya son de confianza. La CA ra\u00edz solo se instala para acceder por <b>IP cruda</b>, nombres <b>.local</b> o para usar <b>certificados de cliente (mTLS)</b>.")
Sub("9.1  Descargar la CA ra\u00edz")
P("En la tarjeta <b>CA ra\u00edz</b> del panel, pulsa <b>Descargar CA ra\u00edz (.crt)</b>. Obtendr\u00e1s <font face='Courier'>rootCA.crt</font>.")
Sub("9.2  Instalar la CA ra\u00edz seg\u00fan el sistema")
Tbl(["Sistema","C\u00f3mo instalar la CA ra\u00edz (rootCA.crt)"],
    [["Windows","Doble clic \u2192 Instalar certificado \u2192 Equipo local \u2192 \u201cEntidades de certificaci\u00f3n ra\u00edz de confianza\u201d."],
     ["Android","Ajustes \u2192 Seguridad \u2192 Cifrado y credenciales \u2192 Instalar certificado \u2192 Certificado de CA."],
     ["iOS / iPadOS","Env\u00eda el .crt (AirDrop/correo) \u2192 Ajustes \u2192 Perfil descargado \u2192 Instalar. Luego Ajustes \u2192 General \u2192 Informaci\u00f3n \u2192 <b>Ajustes de confianza de certificados</b> y act\u00edvalo."],
     ["macOS","Llavero \u2192 Sistema \u2192 importa el .crt \u2192 marca \u201cConfiar siempre\u201d."],
     ["Linux","cp rootCA.crt /usr/local/share/ca-certificates/ y ejecuta <font face='Courier'>update-ca-certificates</font>."],
     ["Firefox","Usa su propio almac\u00e9n: Ajustes \u2192 Certificados \u2192 Autoridades \u2192 Importar."]],
    [30*mm, 135*mm])
Sub("9.3  Instalar un certificado de cliente (.p12, mTLS)")
P("El <font face='Courier'>.p12</font> se genera con <b>+ Cert cliente</b> (su contrase\u00f1a se consulta con <font face='Courier'>LocalCA p12pass &lt;nombre&gt;</font>). C\u00f3pialo al dispositivo e impr\u00f3talo:")
B("<b>Windows:</b> doble clic en el .p12 \u2192 asistente de importaci\u00f3n \u2192 escribe la contrase\u00f1a \u2192 almac\u00e9n \u201cPersonal\u201d.")
B("<b>Android / iOS:</b> Ajustes \u2192 instalar certificado \u2192 selecciona el .p12 \u2192 escribe la contrase\u00f1a.")
B("El navegador/cliente lo ofrecer\u00e1 cuando un servicio pida certificado de cliente (mTLS).")

# ========================= 10 =========================
H(10, "Home Assistant y la app m\u00f3vil")
P("Hay tres formas de usar Home Assistant con LocalCA, de la m\u00e1s sencilla a la m\u00e1s segura. Elige la que encaje con tu caso.")

Sub("10.1  Con Caddy y Let's Encrypt (lo m\u00e1s f\u00e1cil, dentro y fuera)")
P("Publica HA con un host propio a trav\u00e9s de Caddy. Como HA sirve HTTPS con su propio certificado, usa el esquema <b>https (sin verificar)</b>:")
Code(['LocalCA caddyadd ha 192.168.1.20:8123 https-noverify       # ha.tudominio.com',
      'LocalCA caddyadd @ 192.168.1.20:8124 https-noverify tudominio.net   # apex .net'])
P("Con el <b>split-horizon</b> activado, el nombre resuelve a la IP del router dentro de casa y a tu IP p\u00fablica fuera: <b>la misma URL vale dentro y fuera</b>, con candado v\u00e1lido de Let's Encrypt. En la app: <b>Ajustes \u2192 Compa\u00f1ero \u2192 Configuraci\u00f3n del servidor</b>, pon la misma <font face='Courier'>https://ha.tudominio.com</font> como <b>URL interna</b> y <b>externa</b>.")
Note("Si ves un '400: Bad Request' al entrar por el proxy, a HA le falta confiar en el router: a\u00f1ade en su configuration.yaml 'http: use_x_forwarded_for: true' y 'trusted_proxies' con la IP del router (p. ej. 192.168.1.1). Tras reiniciar HA, entra bien.")

Sub("10.2  Sin HTTPS (solo http, red local)")
P("Si solo usas HA dentro de casa y no quieres l\u00edos con certificados, acc\u00e9dele directamente por <b>http</b>, sin pasar por Caddy:")
B("En la app: <b>URL interna</b> = <font face='Courier'>http://192.168.1.20:8123</font> (la IP y el puerto de HA). Deja la <b>URL externa</b> vac\u00eda, o \u00fasala solo cuando est\u00e9s en tu WiFi.")
B("Si prefieres que un servicio que habla http pase igualmente por Caddy, a\u00f1ade la ruta con esquema <b>http</b> (<font face='Courier'>LocalCA caddyadd ... http</font>): Caddy da HTTPS v\u00e1lido hacia fuera y habla http con el servicio por detr\u00e1s.")
Note("El tr\u00e1fico http va <b>sin cifrar</b>: \u00fasalo solo en una red de confianza y <b>nunca</b> lo expongas a internet. Para acceso desde fuera usa 10.1 (Caddy + Let's Encrypt) o 10.3 (certificado de cliente).")

Sub("10.3  Con certificado de cliente (mTLS): que solo entren tus dispositivos")
P("El modo m\u00e1s seguro: HA exige que el dispositivo presente un <b>certificado de cliente</b> firmado por <b>tu</b> CA local; sin \u00e9l no se llega ni a la pantalla de login. Home Assistant lo valida de forma <b>nativa</b> con la opci\u00f3n <font face='Courier'>ssl_peer_certificate</font>.")
P("<b>Paso 1 \u2014 Crear los certificados en LocalCA.</b> Uno de <b>servidor</b> para HA, uno de <b>cliente</b> (.p12) para el m\u00f3vil, y descarga la <b>CA ra\u00edz</b>:")
Code(['LocalCA server ha.tudominio.com "ha.tudominio.com,192.168.1.20"   # servidor HA',
      'LocalCA client movil-DIAZGZA     # cert de cliente (.p12)',
      'LocalCA p12pass movil-DIAZGZA    # ver su contrase\u00f1a'])
P("Quedan en <font face='Courier'>/jffs/addons/LocalCA.d/certs/&lt;nombre&gt;/</font> (servidor: <font face='Courier'>&lt;cn&gt;-fullchain.crt</font> y <font face='Courier'>&lt;cn&gt;.key</font>; cliente: <font face='Courier'>&lt;nombre&gt;.p12</font>). La CA ra\u00edz se baja con <b>Descargar CA ra\u00edz</b> del panel (<font face='Courier'>rootCA.crt</font>, la \u201cLocalCA .crt\u201d).")
P("<b>Paso 2 \u2014 Instalar los certificados en Home Assistant (HAOS).</b> Copia a la carpeta <font face='Courier'>/ssl</font> de HAOS (con el add-on <b>Samba share</b> o <b>Studio Code Server / File editor</b>) el <b>fullchain</b> y la <b>key</b> del servidor y el <b>rootCA.crt</b> (tu CA). Luego, en <font face='Courier'>configuration.yaml</font>:")
Code(['http:',
      '  ssl_certificate: /ssl/ha.tudominio.com-fullchain.crt',
      '  ssl_key: /ssl/ha.tudominio.com.key',
      '  ssl_peer_certificate: /ssl/rootCA.crt   # EXIGE certificado de cliente de tu CA'])
P("Reinicia Home Assistant. Desde ahora sirve HTTPS con tu certificado y <b>solo</b> deja pasar a quien presente un certificado de cliente firmado por tu CA.")
P("<b>Paso 3 \u2014 Instalar el certificado de cliente en el m\u00f3vil.</b> Pasa el <font face='Courier'>.p12</font> y el <font face='Courier'>rootCA.crt</font> al tel\u00e9fono (AirDrop, correo o cable):")
B("<b>iPhone/iPad:</b> abre el <b>rootCA.crt</b> \u2192 Ajustes \u2192 <b>Perfil descargado \u2192 Instalar</b>, y en <b>General \u2192 Informaci\u00f3n \u2192 Ajustes de confianza de certificados</b> act\u00edvalo. Abre luego el <b>.p12</b> \u2192 <b>Instalar</b> y escribe su contrase\u00f1a. La app de HA ofrecer\u00e1 ese certificado de cliente autom\u00e1ticamente al conectar.")
B("<b>Android:</b> Ajustes \u2192 Seguridad \u2192 <b>Cifrado y credenciales \u2192 Instalar certificado</b>: instala el <b>certificado de CA</b> (rootCA.crt) y, por separado, el <b>certificado de usuario / VPN y apps</b> (el .p12, pide su contrase\u00f1a). Al a\u00f1adir el servidor en la app Compa\u00f1ero, elige ese certificado de cliente si te lo pide.")
B("En la app, la direcci\u00f3n del servidor es <font face='Courier'>https://ha.tudominio.com</font> (o <font face='Courier'>https://192.168.1.20:8123</font>): la que sirve HA con mTLS.")
Note("Con mTLS nativo de HA se entra <b>directamente a HA</b> (su :8123), no a trav\u00e9s de Caddy: si Caddy termina el TLS, HA no ver\u00eda el certificado del m\u00f3vil. Usa este modo para blindar HA; usa 10.1 para el acceso p\u00fablico c\u00f3modo. No mezcles ambos en la misma entrada.")

# ========================= 11 =========================
H(11, "Seguridad")
B("La <b>clave privada de la CA ra\u00edz</b> y las <b>credenciales de API del DNS</b> se guardan solo en el router (<font face='Courier'>/jffs/addons/LocalCA.d</font>, permisos 600).")
B("No se muestran en el panel, no se registran en logs, no se env\u00edan a terceros.")
B("Las credenciales DNS las introduces t\u00fa por SSH; el panel no las pide.")
B("La contrase\u00f1a de cada .p12 se guarda protegida y se consulta con <font face='Courier'>LocalCA p12pass</font>.")
B("El <b>Basic Auth</b> de Caddy guarda solo el <b>hash bcrypt</b> de la contrase\u00f1a, nunca el texto plano.")

# ========================= 12 =========================
H(12, "Ayuda y soluci\u00f3n de problemas")
Sub("No aparece la pesta\u00f1a LocalCA")
P("Vuelve a montar la interfaz y recarga la web del router (Ctrl+F5):")
Code(['/jffs/scripts/LocalCA mountui'])
Sub("La emisi\u00f3n de Let's Encrypt falla")
B("Comprueba que guardaste las credenciales: la tarjeta \u201cLet's Encrypt\u201d debe decir <b>configuradas</b>.")
B("Verifica que el dominio lo gestiona el proveedor correcto (Dynu por defecto).")
B("Prueba a emitir a mano y mira el mensaje: <font face='Courier'>LocalCA acmeissue tudominio.com \"*.tudominio.com\"</font>")
Sub("Un host de Caddy da error")
B("Mira el estado: <font face='Courier'>LocalCA caddystatus</font> y el registro <font face='Courier'>/opt/var/log/caddy.log</font>.")
B("Si el backend es HTTPS con certificado propio, usa el esquema <b>https (sin verificar)</b>.")
Sub("Ver el estado y los registros")
Code(['LocalCA list        # certificados de la CA','LocalCA acmelist    # certificados Let\'s Encrypt',
      'logread | grep LocalCA   # mensajes del sistema'])

# ========================= 13 =========================
H(13, "Referencia de comandos")
Tbl(["Comando","Qu\u00e9 hace"],
    [["LocalCA install / uninstall / update","Instalar / desinstalar / actualizar"],
     ["LocalCA cainit [nombre]","Crear la CA ra\u00edz"],
     ["LocalCA server &lt;cn&gt; [sans]","Emitir certificado de servidor (SAN por coma)"],
     ["LocalCA client &lt;cn&gt;","Emitir certificado de cliente + .p12"],
     ["LocalCA revoke &lt;cn&gt;","Revocar un certificado y regenerar la CRL"],
     ["LocalCA list / rootcrt / p12pass &lt;cn&gt;","Listar / mostrar CA ra\u00edz / ver contrase\u00f1a .p12"],
     ["LocalCA acmedns dns_dynu &lt;Id&gt; &lt;Secret&gt;","Guardar credenciales DNS (Dynu)"],
     ["LocalCA acmeissue &lt;dominio&gt; [extra]","Emitir un certificado Let's Encrypt"],
     ["LocalCA acmerenew","Renovar los certificados Let's Encrypt"],
     ["LocalCA proxybackend caddy|npm|none","Elegir el backend de proxy"],
     ["LocalCA deploy &lt;dominio&gt;","Desplegar un certificado al proxy"],
     ["LocalCA caddyinstall","Instalar Caddy (binario + init + firewall :443)"],
     ["LocalCA caddyadd &lt;host|@&gt; &lt;ip:puerto&gt; [esquema] [dominio]","A\u00f1adir/editar ruta (@ = apex; dominio opcional, multi-dominio)"],
     ["LocalCA caddydel &lt;host&gt; [dominio]","Quitar una ruta del proxy"],
     ["LocalCA caddyauth &lt;host&gt; &lt;user&gt; &lt;pass&gt; [dominio]","Proteger un host con usuario/contrase\u00f1a"],
     ["LocalCA caddyauthoff &lt;host&gt; [dominio]","Quitar la protecci\u00f3n de un host"],
     ["LocalCA backup / restore &lt;fichero&gt;","Crear / restaurar copia de seguridad completa"],
     ["LocalCA dnsadd/dnsdel/dnswildcard/setdomain","Gestionar el DNS local (split-horizon)"]],
    [92*mm, 73*mm], code_col=[0])
Sp(4)
story.append(Paragraph("LocalCA \u00b7 for Entware Add-ons \u00b7 by DIAZGZA \u00b7 Licencia MIT", SMALLC))

# ========================= Pie de pagina =========================
def footer(canvas, doc):
    canvas.saveState()
    canvas.setFont("Helvetica", 7.5)
    canvas.setFillColor(C_GREY)
    canvas.drawString(20*mm, 10*mm, f"LocalCA {VERSION} \u00b7 for Entware Add-ons \u00b7 by DIAZGZA")
    canvas.drawRightString(190*mm, 10*mm, f"P\u00e1gina {doc.page}")
    canvas.setStrokeColor(C_BOXBD); canvas.setLineWidth(0.5)
    canvas.line(20*mm, 13*mm, 190*mm, 13*mm)
    canvas.restoreState()

doc = SimpleDocTemplate(OUT, pagesize=A4, title="Manual LocalCA " + VERSION, author="DIAZGZA",
                        leftMargin=20*mm, rightMargin=20*mm, topMargin=18*mm, bottomMargin=18*mm)
doc.build(story, onFirstPage=lambda c,d: None, onLaterPages=footer)
print("OK ->", OUT)
