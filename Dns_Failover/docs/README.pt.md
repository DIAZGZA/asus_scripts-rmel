<p align="center"><img src="../assets/logo.png" alt="DNS FaiLover" width="460"/></p>

<p align="center">
<a href="../README.md">Español</a> ·
<a href="README.en.md">English</a> ·
<a href="README.fr.md">Français</a> ·
<a href="README.it.md">Italiano</a> ·
<a href="README.de.md">Deutsch</a> ·
<a href="README.pt.md">Português</a>
</p>

# DNS FaiLover

Um segundo provedor **DDNS** com **failover de DNS por saúde** para routers **Asuswrt‑Merlin**. Faz parte do hub [`asus_scripts-rmel`](https://github.com/DIAZGZA/asus_scripts-rmel): adiciona um separador próprio à interface do router.

Faz duas coisas ao mesmo tempo:

- **Redundância de provedor** — publica o teu IP público num **segundo** provedor DNS/DDNS, de modo que, se o DNS do teu provedor principal (p. ex. Dynu) tiver uma falha, o teu domínio continua a resolver.
- **Failover por saúde** — vigia um alvo (o teu site ou serviço principal) e, se **cair**, comuta o registo DNS para um **IP de reserva** (p. ex. o IP público da tua outra casa, que chega aos serviços pela VPN). Quando o primário recupera, volta sozinho.

Integra‑se com o **[LocalCA](https://github.com/DIAZGZA/asus_scripts-rmel)**: lê dele o domínio e o IP, pode pedir‑lhe que **implemente o certificado wildcard e recarregue o Caddy** no site de reserva na comutação, e escreve um **ficheiro de estado** para que o LocalCA/o painel reflitam que site está a servir.

## Lista de provedores

Apoia‑se no **inadyn** (incluído no Asuswrt‑Merlin) para uma lista ampla, mais um **driver próprio para Gandi LiveDNS**:

`Dynu` · `Cloudflare` · `DuckDNS` · `No‑IP` · `FreeDNS (afraid.org)` · `DynDNS / dyndns2` · `Google Domains` · `OVH` · `deSEC` · `DNSExit` · `DNS‑O‑Matic` · `dynv6` · `SPDYN` · `Strato` · `ZoneEdit` · `easyDNS` · `nsupdate.info` · `freemyip` · `ChangeIP` · **`Gandi LiveDNS`** · `Personalizado (dyndns2)`

## Requisitos

- Router ASUS com **Asuswrt‑Merlin** e **Entware** (`/opt`), com o hub `asus_scripts-rmel`.
- **inadyn** (vem com o Merlin) para todos os provedores exceto Gandi.
- Uma conta no segundo provedor DDNS/DNS escolhido.
- *(Opcional mas recomendado)* o addon **LocalCA**, para a integração de certificados.

## Instalação

Por SSH no router (como o resto do hub):

```sh
curl -fsL https://raw.githubusercontent.com/DIAZGZA/asus_scripts-rmel/main/Dns_Failover/instalar.sh | sh
```

Depois abre a interface do router → menu lateral → separador **«DNS FaiLover»**. Da primeira vez, recarrega com **Ctrl+F5**.

## Configuração (a partir do painel)

| Campo | O que é |
|---|---|
| **Modo** | *Ambos* (redundância + failover), só *redundância* ou só *failover*. |
| **Provedor DDNS** | O segundo provedor (lista acima). |
| **Host / FQDN** | O nome a atualizar nesse provedor. |
| **Utilizador / ID / Zona** e **Palavra‑passe / Token / API key** | Credenciais do provedor (a dica do painel diz o que pôr). Guardadas **só no router** (`dnsfailover.conf`, `600`). |
| **Extra** | Para Gandi, o teu domínio base; para *Personalizado*, os parâmetros `dyndns2` do inadyn. |
| **Alvo a vigiar** | O que se verifica para saber se o primário está vivo: um URL, um host (ping) ou `host:porta`. |
| **IP de reserva** | IP a publicar quando o primário cai (normalmente o IP público do outro site). |
| **IP primário** | Opcional; vazio = IP público (WAN) automático do router. |
| **Implementar cert com LocalCA** | Na comutação, pedir ao LocalCA que implemente o certificado e recarregue o Caddy. |

O botão **Testar agora** publica de imediato e informa o resultado. O **watchdog** (cron, a cada 5 min) vigia a saúde e comuta sozinho.

## Como funciona o failover entre dois sites

Instala‑o em **cada router** (p. ex. casa A e casa B). Em cada um, define o *alvo a vigiar* como o serviço do **outro** site e o *IP de reserva* como o **próprio**. Quando um site deteta que o principal caiu, publica o seu IP no segundo DNS, para que o domínio resolva para o site que continua de pé (que chega aos serviços do caído pela VPN). Ao recuperar, o DNS volta ao site principal.

## Segurança

- As credenciais dos provedores são guardadas **só no router**, em `dnsfailover.conf` com permissões `600`, e nunca saem dele exceto para o provedor escolhido.
- O painel nunca mostra as chaves guardadas (apenas indica que existem).

## Desinstalar

No router: `dnsfailover.sh desinstalar` (ou a partir do amtm). Remove o separador e o cron; a configuração em `/jffs/addons/dnsfailover` é conservada caso reinstales (apaga‑a à mão se quiseres).

## Aviso

Projeto pessoal, sem relação com a ASUS nem com os provedores DNS mencionados. Usa por tua conta e risco.

---
<p align="right"><sub>DIAZGZA · asus_scripts-rmel</sub></p>
