# -*- coding: utf-8 -*-
"""Genera las MAQUETAS (mockups) del panel LocalCA para el manual avanzado.
Datos 100% genericos (tudominio.com/.net, 192.168.1.x). Salida: assets/manual-img/*.png
Uso:  python make_manual_images.py
"""
import os
from PIL import Image, ImageDraw, ImageFont

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "assets", "manual-img")
os.makedirs(OUT, exist_ok=True)

# ---- Paleta (igual que el panel real) ----
BG      = (8, 20, 33)        # fondo pagina
CARD    = (14, 27, 46)       # #0e1b2e
CARD2   = (16, 36, 58)
BORDER  = (43, 59, 82)       # #2b3b52
TEAL    = (46, 224, 176)     # #2ee0b0
BLUE    = (31, 111, 255)     # #1f6fff
AMBER   = (255, 229, 138)    # codigo
AMBERB  = (255, 210, 31)     # badges
RED     = (224, 106, 106)
TXT     = (232, 240, 248)
TXT2    = (207, 224, 255)    # #cfe0ff
MUTED   = (159, 179, 200)    # #9fb3c8
INBG    = (10, 22, 38)
INBD    = (50, 70, 95)
DARKTX  = (8, 18, 30)
OKGRN   = (46, 204, 113)

FD = "C:/Windows/Fonts/"
def F(size, bold=False, mono=False):
    if mono:
        for c in (["consolab.ttf"] if bold else ["consola.ttf"]):
            if os.path.exists(FD+c): return ImageFont.truetype(FD+c, size)
    else:
        for c in (["segoeuib.ttf","arialbd.ttf"] if bold else ["segoeui.ttf","arial.ttf"]):
            if os.path.exists(FD+c): return ImageFont.truetype(FD+c, size)
    return ImageFont.load_default()

def rr(d, box, rad, fill=None, outline=None, width=1):
    d.rounded_rectangle(box, radius=rad, fill=fill, outline=outline, width=width)

def tw(d, s, font):
    b = d.textbbox((0,0), s, font=font); return b[2]-b[0]

def txt(d, xy, s, font, fill, anchor="la"):
    d.text(xy, s, font=font, fill=fill, anchor=anchor)

def badge(d, x, y, n, r=15):
    d.ellipse([x-r, y-r, x+r, y+r], fill=AMBERB)
    txt(d, (x, y+1), str(n), F(int(r*1.1), bold=True), DARKTX, "mm")

def button(d, x, y, label, kind="teal", pad=14, h=30):
    f = F(15, bold=True); w = tw(d, label, f) + pad*2
    cols = {"teal":(TEAL,DARKTX),"blue":(BLUE,(255,255,255)),"red":(RED,(255,255,255)),
            "grey":((70,86,100),(230,238,245)),"ghost":(None,TXT2)}
    bg, fg = cols[kind]
    if bg: rr(d, [x, y, x+w, y+h], 7, fill=bg)
    else:  rr(d, [x, y, x+w, y+h], 7, outline=INBD, width=1)
    txt(d, (x+w/2, y+h/2), label, f, fg, "mm")
    return w

def inp(d, x, y, w, value, placeholder=False, h=30):
    rr(d, [x, y, x+w, y+h], 6, fill=INBG, outline=INBD, width=1)
    txt(d, (x+9, y+h/2), value, F(14, mono=True), (MUTED if placeholder else TXT), "lm")
    return h

def label(d, x, y, s, size=13):
    txt(d, (x, y), s, F(size), MUTED, "lb")

def card(d, box, title, accent=TEAL):
    rr(d, box, 11, fill=CARD, outline=BORDER, width=1)
    if title:
        txt(d, (box[0]+16, box[1]+15), title, F(15, bold=True), accent, "lm")
    return box[0]+16, box[1]+ (34 if title else 14)

def livedot(d, x, y, s="en linea", col=TEAL):
    d.ellipse([x, y-4, x+8, y+4], fill=col)
    txt(d, (x+13, y), s, F(12), MUTED, "lm")

def frame(w, h, title="LocalCA  \u00b7  router ASUS"):
    """Ventana del panel con barra de titulo."""
    img = Image.new("RGB", (w, h), BG); d = ImageDraw.Draw(img)
    rr(d, [0,0,w-1,h-1], 14, fill=BG, outline=BORDER, width=2)
    # barra de titulo
    rr(d, [1,1,w-2,40], 12, fill=(10,24,40))
    d.rectangle([1,28,w-2,40], fill=(10,24,40))
    for i,c in enumerate([(224,106,106),(255,210,31),(46,204,113)]):
        d.ellipse([16+i*18, 14, 28+i*18, 26], fill=c)
    txt(d, (w/2, 20), title, F(14, bold=True), TXT2, "mm")
    return img, d

def save(img, name):
    p = os.path.join(OUT, name); img.save(p); print("  ->", name, img.size)

# ============================================================= 1. PANEL (mapa)
def fig_overview():
    W,H = 1180, 910; img,d = frame(W,H); x0=22; cw=W-44
    y=54
    # barra superior de acciones
    bx,by = card(d, [x0,y,x0+cw,y+58], "")
    btnx = x0+16
    for lb,k in [("+ Cert servidor","teal"),("+ Cert cliente (.p12)","teal"),("+ Let's Encrypt","blue"),("Buscar actualizaciones","grey")]:
        btnx += button(d, btnx, y+14, lb, k) + 10
    badge(d, x0+cw-18, y+29, 1)
    y+=58+16
    # fila: CA raiz | Let's Encrypt
    colw=(cw-16)//2
    ix,iy = card(d, [x0,y,x0+colw,y+150], "CA ra\u00edz")
    livedot(d, ix, iy+8, "activa  \u00b7  caduca 2036")
    txt(d,(ix,iy+34),"Entidad: LocalCA DIAZGZA Root", F(13), TXT2,"lm")
    button(d, ix, iy+56, "Descargar CA ra\u00edz (.crt)","grey")
    badge(d, x0+colw-18, y+18, 2)
    jx,jy = card(d, [x0+colw+16,y,x0+cw,y+150], "Let's Encrypt (DNS-01)")
    livedot(d, jx, jy+8, "acme.sh instalado")
    txt(d,(jx,jy+34),"Proveedor DNS: Dynu", F(13), TXT2,"lm")
    txt(d,(jx,jy+58),"Credenciales: ", F(13), TXT2,"lm")
    txt(d,(jx+95,jy+58),"configuradas", F(13,bold=True), OKGRN,"lm")
    badge(d, x0+cw-18, y+18, 3)
    y+=150+16
    # Proxy card
    px,py = card(d, [x0,y,x0+cw,y+84], "Proxy inverso (backend)")
    txt(d,(px,py+8),"Backend actual:", F(13), TXT2,"lm")
    txt(d,(px+120,py+8),"caddy", F(13,bold=True), TEAL,"lm")
    button(d, px, py+30, "Cambiar backend","grey")
    button(d, px+170, py+30, "caddy  \u00b7  npm  \u00b7  none","ghost")
    badge(d, x0+cw-18, y+22, 4)
    y+=84+16
    # tabla certificados
    tx,ty = card(d, [x0,y,x0+cw,y+170], "Certificados")
    _table(d, tx, ty+6, cw-32,
        ["Nombre","Tipo","Caduca","Estado","Acciones"],
        [["ha.tudominio.com","servidor","2027","vigente","Revocar  \u00b7  Desplegar"],
         ["iPhone-DIAZGZA","cliente .p12","2027","vigente","Revocar"],
         ["*.tudominio.com","Let's Encrypt","Mar 2027","vigente","Desplegar"]],
        [0.30,0.17,0.13,0.14,0.26], hiacc=4)
    badge(d, x0+cw-18, y+18, 5)
    y+=170+16
    # DNS local
    dx,dy = card(d, [x0,y,x0+cw,y+198], "DNS local (split-horizon)")
    _table(d, dx, dy+6, cw-32,
        ["Hostname (editable)","Dominio","IP","Acci\u00f3n"],
        [["nas","tudominio.com","192.168.1.30","Aplicar  \u00b7  Quitar"],
         ["ha","tudominio.com","192.168.1.20","Aplicar  \u00b7  Quitar"]],
        [0.34,0.22,0.22,0.22])
    button(d, dx, dy+124, "Activar comod\u00edn","grey")
    inp(d, dx+185, dy+124, 190, "192.168.1.1 (router)", True)
    badge(d, x0+cw-18, y+18, 6)
    y+=198+16
    # Caddy + backup (dos col)
    c2=(cw-16)//2
    card(d, [x0,y,x0+c2,y+70], "Proxy inverso (Caddy)")
    txt(d,(x0+16,y+44),"host \u2192 backend  \u00b7  rutas, Basic Auth, instalar", F(12), MUTED,"lm")
    badge(d, x0+c2-18, y+18, 7)
    card(d, [x0+c2+16,y,x0+cw,y+70], "Copia de seguridad")
    txt(d,(x0+c2+32,y+44),"Crear copia  \u00b7  Restaurar  (.tar.gz)", F(12), MUTED,"lm")
    badge(d, x0+cw-18, y+18, 8)
    save(img, "01_overview.png")

def _table(d, x, y, w, headers, rows, fr, hiacc=None, rowh=30):
    # cabecera
    rr(d, [x,y,x+w,y+rowh], 6, fill=(26,40,58))
    cx=x
    for i,hname in enumerate(headers):
        txt(d,(cx+10,y+rowh/2),hname,F(12,bold=True),TXT,"lm"); cx+=int(w*fr[i])
    yy=y+rowh
    for r in rows:
        cx=x
        d.line([x,yy+rowh,x+w,yy+rowh], fill=BORDER, width=1)
        for i,c in enumerate(r):
            col = TEAL if (hiacc is not None and i==hiacc) else TXT2
            fnt = F(12, mono=(i<4 and i in (0,) ), ) if False else F(12)
            txt(d,(cx+10,yy+rowh/2),c,F(12),col,"lm"); cx+=int(w*fr[i])
        yy+=rowh

# ============================================================= 2. EMITIR
def fig_issue():
    W,H=1180,600; img,d=frame(W,H); x0=22; cw=W-44; y=56
    txt(d,(x0+4,y),"Emitir / generar certificados",F(17,bold=True),TXT,"lm"); y+=38
    colw=(cw-16)//2
    # Servidor
    sx,sy=card(d,[x0,y,x0+colw,y+296],"Certificado de SERVIDOR (CA local)")
    label(d,sx,sy+18,"Nombre (CN)"); badge(d,sx+colw-40,sy+6,1)
    inp(d,sx,sy+24,colw-48,"ha.tudominio.com")
    label(d,sx,sy+78,"SAN (opcional): comod\u00edn / IP / .local, por coma")
    inp(d,sx,sy+84,colw-48,"*.tudominio.com,192.168.1.20")
    button(d,sx,sy+134,"Emitir servidor","teal"); badge(d,sx+colw-40,sy+149,2)
    txt(d,(sx,sy+190),"CLI equivalente:",F(12),MUTED,"lm")
    _code(d,sx,sy+206,colw-48,['LocalCA server ha.tudominio.com \\','  "*.tudominio.com,192.168.1.20"'])
    # Cliente
    kx,ky=card(d,[x0+colw+16,y,x0+cw,y+296],"Certificado de CLIENTE (.p12, mTLS)")
    label(d,kx,ky+18,"Nombre del cliente"); badge(d,kx+colw-40,ky+6,1)
    inp(d,kx,ky+24,colw-48,"iPhone-DIAZGZA")
    button(d,kx,ky+70,"Emitir cliente (.p12)","teal"); badge(d,kx+colw-40,ky+85,2)
    txt(d,(kx,ky+120),"La contrase\u00f1a del .p12 es aleatoria.",F(12),MUTED,"lm")
    txt(d,(kx,ky+140),"Verla:",F(12),MUTED,"lm"); badge(d,kx+colw-40,ky+131,3)
    _code(d,kx,ky+160,colw-48,['LocalCA p12pass iPhone-DIAZGZA'])
    txt(d,(kx,ky+212),"Lo firma TU CA local (no Let\u2019s Encrypt).",F(12),MUTED,"lm")
    y+=296+20
    # Let's Encrypt
    lx,ly=card(d,[x0,y,x0+cw,y+150],"Let's Encrypt comod\u00edn (DNS-01, con Dynu)")
    txt(d,(lx,ly+16),"1) Guarda las credenciales de la API del DNS (por SSH, nunca en el panel).  2) Emite el comod\u00edn.",F(12),TXT2,"lm")
    _code(d,lx,ly+40,cw-32,['LocalCA acmedns dns_dynu TU_CLIENT_ID TU_SECRET',
                            'LocalCA acmeissue tudominio.com "*.tudominio.com"'])
    save(img,"02_issue.png")

def _code(d,x,y,w,lines,h=None):
    hh=len(lines)*20+14
    rr(d,[x,y,x+w,y+hh],6,fill=(6,14,24),outline=(24,38,56),width=1)
    for i,l in enumerate(lines):
        col = AMBER if "#" not in l else AMBER
        # colorear comentario
        if "#" in l:
            pre,cm=l.split("#",1)
            txt(d,(x+10,y+9+i*20),pre,F(13,mono=True),AMBER,"la")
            txt(d,(x+10+tw(d,pre,F(13,mono=True)),y+9+i*20),"#"+cm,F(13,mono=True),(143,211,255),"la")
        else:
            txt(d,(x+10,y+9+i*20),l,F(13,mono=True),AMBER,"la")
    return hh

# ============================================================= 3. CERTIFICADOS/DESPLEGAR
def fig_certs():
    W,H=1180,470; img,d=frame(W,H); x0=22; cw=W-44; y=56
    txt(d,(x0+4,y),"Tabla de certificados: revocar y DESPLEGAR",F(17,bold=True),TXT,"lm"); y+=40
    tx,ty=card(d,[x0,y,x0+cw,y+250],"Certificados")
    _table(d,tx,ty+6,cw-32,
        ["Nombre","Tipo","Caduca","Estado","Acciones"],
        [["ha.tudominio.com","servidor","2027","vigente","Revocar   Desplegar"],
         ["*.tudominio.com","Let's Encrypt","Mar 2027","vigente","Desplegar"],
         ["nas.tudominio.com","servidor","2027","revocado","\u2014"]],
        [0.30,0.17,0.13,0.14,0.26], hiacc=4)
    # callouts
    badge(d,tx+cw-70,ty+42,1)
    badge(d,tx+cw-70,ty+72,2)
    y+=250+18
    txt(d,(x0+4,y),"1)  Revocar: anula el certificado y regenera la CRL.",F(13),TXT2,"lm"); y+=26
    txt(d,(x0+4,y),"2)  Desplegar: copia ese certificado al proxy (Caddy) y lo recarga, para que lo sirva.",F(13),TXT2,"lm"); y+=26
    txt(d,(x0+4,y),"     Los comodines de Let's Encrypt se despliegan solos al emitir/renovar; el bot\u00f3n es para hacerlo a mano.",F(12),MUTED,"lm")
    save(img,"03_certs.png")

# ============================================================= 4. CADDY (redirigir)
def fig_caddy():
    W,H=1180,640; img,d=frame(W,H); x0=22; cw=W-44; y=56
    txt(d,(x0+4,y),"Proxy inverso (Caddy): redirigir host \u2192 backend",F(17,bold=True),TXT,"lm"); y+=40
    # Form anadir/editar
    fx,fy=card(d,[x0,y,x0+cw,y+170],"A\u00f1adir / editar ruta")
    label(d,fx,fy+20,"host"); inp(d,fx,fy+26,150,"ha")
    badge(d,fx+75,fy+8,1)
    txt(d,(fx+160,fy+41),".",F(16),MUTED,"lm")
    label(d,fx+175,fy+20,"dominio"); inp(d,fx+175,fy+26,200,"tudominio.com")
    badge(d,fx+275,fy+8,2)
    txt(d,(fx+385,fy+41),"\u2192",F(18),MUTED,"lm")
    label(d,fx+415,fy+20,"backend ip:puerto"); inp(d,fx+415,fy+26,230,"192.168.1.20:8123")
    badge(d,fx+610,fy+8,3)
    label(d,fx+660,fy+20,"esquema"); inp(d,fx+660,fy+26,230,"https (sin verificar)")
    badge(d,fx+775,fy+8,4)
    button(d,fx,fy+80,"Aplicar ruta","teal"); badge(d,fx+120,fy+95,5)
    txt(d,(fx,fy+130),"host @ = dominio ra\u00edz (apex).  El dominio se autocompleta con los que ya conoces.",F(12),MUTED,"lm")
    y+=170+18
    # tabla rutas
    tx,ty=card(d,[x0,y,x0+cw,y+210],"Rutas")
    _table(d,tx,ty+6,cw-32,
        ["Host (FQDN)","Backend","Esquema","Acciones"],
        [["ha.tudominio.com","192.168.1.20:8123","https-nv","Editar  Proteger  Quitar"],
         ["nas.tudominio.com","192.168.1.30:5000","http","Editar  Proteger  Quitar"],
         ["tudominio.com (apex)","192.168.1.1:8443","https-nv","Editar  Proteger  Quitar"]],
        [0.33,0.26,0.16,0.25], hiacc=3)
    y+=210+16
    txt(d,(x0+4,y),"Editar precarga el formulario \u00b7 Proteger a\u00f1ade usuario/contrase\u00f1a (Basic Auth) \u00b7 Quitar elimina la ruta.",F(13),TXT2,"lm"); y+=24
    _code(d,x0+4,y,cw-8,['LocalCA caddyadd ha 192.168.1.20:8123 https-noverify tudominio.com   # redirige ha.tudominio.com',
                         'LocalCA caddyadd @  192.168.1.1:8443  https-noverify                 # apex -> panel del router'])
    save(img,"04_caddy.png")

# ============================================================= 5. DNS local
def fig_dns():
    W,H=1180,508; img,d=frame(W,H); x0=22; cw=W-44; y=56
    txt(d,(x0+4,y),"DNS local (split-horizon): el comod\u00edn vale dentro de casa",F(17,bold=True),TXT,"lm"); y+=40
    tx,ty=card(d,[x0,y,x0+cw,y+210],"Dispositivos en l\u00ednea  (como la ventana DHCP)")
    _table(d,tx,ty+6,cw-32,
        ["Hostname (editable)","Dominio","IP (LAN)","Acci\u00f3n"],
        [["nas","tudominio.com","192.168.1.30","Aplicar   Quitar"],
         ["ha","tudominio.com","192.168.1.20","Aplicar   Quitar"],
         ["(escribe un nombre\u2026)","tudominio.com","192.168.1.55","Aplicar"]],
        [0.34,0.22,0.22,0.22])
    badge(d,tx+255,ty+111,1); badge(d,tx+int((cw-32)*0.90),ty+111,2)
    y+=210+16
    bx,by=card(d,[x0,y,x0+cw,y+120],"Comod\u00edn split-horizon")
    txt(d,(bx,by+14),"Manda *.tudominio.com al proxy del router (Caddy) dentro de casa, con un solo certificado.",F(12),TXT2,"lm")
    label(d,bx,by+44,"IP del proxy (el router si usas Caddy)")
    inp(d,bx,by+50,210,"192.168.1.1 (router)")
    button(d,bx+230,by+50,"Activar comod\u00edn","teal"); badge(d,bx+405,by+65,3)
    y+=120+14
    txt(d,(x0+4,y),"1) escribe el nombre  \u00b7  2) pulsa Aplicar (crea address=/nombre.dominio/IP)  \u00b7  3) comod\u00edn: *.dominio \u2192 router",F(12),MUTED,"lm")
    save(img,"05_dns.png")

# ============================================================= 6. BACKUP
def fig_backup():
    W,H=1180,430; img,d=frame(W,H); x0=22; cw=W-44; y=56
    txt(d,(x0+4,y),"Copia de seguridad y restauraci\u00f3n",F(17,bold=True),TXT,"lm"); y+=40
    bx,by=card(d,[x0,y,x0+cw,y+230],"Copia de seguridad")
    button(d,bx,by+14,"Crear copia","teal"); badge(d,bx+120,by+29,1)
    _table(d,bx,by+60,cw-32,
        ["Fichero","Fecha","Tama\u00f1o","Acci\u00f3n"],
        [["localca-backup-20261224.tar.gz","24/12/2026","533 KB","Restaurar"],
         ["localca-backup-20261220.tar.gz","20/12/2026","528 KB","Restaurar"]],
        [0.46,0.20,0.16,0.18], hiacc=3)
    badge(d,bx+int((cw-32)*0.9),by+92,2)
    txt(d,(bx,by+170),"Guarda en un .tar.gz (600) TODO: CA+clave, certificados, cuenta/certs LE, credenciales DNS,",F(12),MUTED,"lm")
    txt(d,(bx,by+190),"rutas y Basic Auth de Caddy, dominio y DNS local.  Contiene claves \u2192 s\u00e1cala por SCP, no la subas a internet.",F(12),MUTED,"lm")
    save(img,"06_backup.png")

if __name__ == "__main__":
    print("Generando maquetas en", OUT)
    fig_overview(); fig_issue(); fig_certs(); fig_caddy(); fig_dns(); fig_backup()
    print("Listo.")
