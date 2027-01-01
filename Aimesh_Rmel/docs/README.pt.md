<p align="center">
  <img src="../assets/logo.png" width="470" alt="AiMesh Rmel para Asuswrt-Merlin"/>
</p>

<p align="center">
  <b>Gestão avançada de nós AiMesh para routers ASUS com Asuswrt-Merlin.</b><br>
  Um separador próprio na interface do router, parte do hub <a href="https://github.com/DIAZGZA/asus_scripts-rmel">asus_scripts-rmel</a>.
</p>

<p align="center">
  <a href="../README.md">Español</a> ·
  <a href="README.en.md">English</a> ·
  <a href="README.fr.md">Français</a> ·
  <a href="README.it.md">Italiano</a> ·
  <a href="README.de.md">Deutsch</a> ·
  <b>Português</b>
</p>

---

## O que é

**AiMesh Rmel** acrescenta um separador **«AiMesh»** à interface web do teu router principal (CAP), a partir do qual vês e geres **todos os nós AiMesh** da malha, com muito mais detalhe do que a interface de origem.

O router principal consulta cada nó por SSH (`dbclient`, usando o mesmo utilizador e palavra-passe de administrador da rede) e reúne tudo num único painel. Não é preciso instalar nada nos nós.

## Funções

| Área | O que mostra / faz |
|------|--------------------|
| 🗺️ **Inventário** | IP, MAC, modelo, firmware, tempo ligado, temperatura, CPU e RAM de cada nó; online / inacessível |
| 📡 **Malha por banda** | SSID da rede mesh em **2,4 / 5 / 6 GHz** |
| 🔗 **Backhaul** | Tipo de ligação ao router (WiFi 5 GHz / 2,4 GHz ou cabo), **RSSI** e **velocidade** da ligação ↓/↑ |
| 🧩 **Portas Ethernet** | Estado e velocidade de cada porta + **contadores** RX/TX, **erros** e **colisões** (por porta) |
| 📶 **Clientes WiFi** | Por banda, com **velocidade de ligação**, **RSSI**, **tempo de ligação**, **pacotes e bytes RX/TX** e **retransmissões** por dispositivo |
| 🔌 **Clientes por cabo** | Equipamentos atrás do nó, com a respetiva **porta** (presença; ver nota) |
| 💾 **USB e serviços** | Armazenamento USB montado, Entware e serviços ativos do nó |
| ⬆️ **Atualizar firmware** | Flash direto de um nó com uma imagem `.pkgtb` do USB do router, com **verificação de modelo** e reinício vigiado |
| 🔄 **Reiniciar / Re-onboard** | Reinicia o nó ou força a reconexão do backhaul |
| 🗄️ **Cópia de segurança** | Empacota a `/jffs` (com permissões) + `nvram` do nó e envia para **SMB** e/ou **FTP** |
| 📄 **Relatório PDF** | Exporta todo o painel para PDF a partir do navegador |

> **Nota sobre clientes por cabo:** o comutador destes routers **não** expõe contadores por dispositivo (RX/TX/colisões por MAC), apenas **por porta**. Por isso, dos equipamentos com fios mostra-se a presença e a porta, e os contadores de tráfego são dados por porta (secção «Portas Ethernet»). É o máximo possível neste hardware.

## Requisitos

- Um router ASUS com **Asuswrt-Merlin** como **router principal (CAP)** de uma rede AiMesh.
- **Custom scripts (JFFS)** ativados (*Administração → Sistema*).
- **SSH** ativado no router e nos nós (porta 222) — os nós AiMesh partilham-no com o CAP.
- As **credenciais de administrador** da rede (ver abaixo).
- *(Opcional)* Uma **USB** no router para as imagens de firmware e, se quiseres, como origem das cópias.

## Instalação

Por SSH no **router principal**:

```sh
curl -fsL https://raw.githubusercontent.com/DIAZGZA/asus_scripts-rmel/main/Aimesh_Rmel/instalar.sh | sh
```

Depois abre a interface do router e vai ao separador **«AiMesh»**. (Se não aparecer, recarrega com **Ctrl + F5**.)

## Credenciais

O addon precisa do utilizador e palavra-passe de administrador da rede para falar com os nós:

- Se tiveres o **MerlinAU** instalado, obtém-nas automaticamente da sua configuração.
- Caso contrário, define-as à mão por SSH:

```sh
/jffs/addons/aimeshrmel/aimesh.sh creds <utilizador> <palavra_passe_admin>
```

Ficam guardadas apenas no router, em `aimesh.conf` com permissões `600`. **Nunca saem do router.**

## Cópias de segurança (SMB / FTP)

Edita `/jffs/addons/aimeshrmel/aimesh.conf` e adiciona o destino que quiseres:

```ini
# SMB (Samba / pasta de rede)
smb_unc=//192.168.1.10/backups
smb_user=utilizador
smb_pass=palavrapasse
smb_path=aimesh-backup

# FTP
ftp_host=192.168.1.10
ftp_user=utilizador
ftp_pass=palavrapasse
ftp_path=/aimesh-backup
```

Depois, o botão **«Backup»** de cada nó cria a cópia e envia-a para o destino configurado.

## Firmware dos nós

1. Copia a imagem oficial `.pkgtb` do modelo do nó para uma USB do router (por omissão procura-se na primeira USB montada; configurável com `fwdir=` em `aimesh.conf`).
2. No separador AiMesh, expande **«Atualizar firmware»** do nó, escolhe a imagem e carrega em **«Flashear este nó»**.
3. O addon verifica que a imagem é do modelo certo, inicia sessão no nó e envia-a por `upgrade.cgi`. O nó valida, grava e reinicia (~1-2 min) com re-onboarding.

> ⚠️ O flash só afeta o **nó** escolhido, nunca o router principal. Ainda assim, não desligues nada durante o processo.

## Segurança e privacidade

- Tudo acontece **dentro da tua rede**: o router fala com os seus nós por SSH; nada é enviado para a Internet.
- As credenciais ficam guardadas apenas no router (`aimesh.conf`, permissões `600`).
- O agente que corre em cada nó (`nodeagent.sh`) é de **só leitura**: não altera nada do nó.
- As ações que modificam um nó (reiniciar, re-onboard, flashear, cópia) pedem **confirmação** e ficam registadas em `aimesh.log`.

## Desinstalar

```sh
/jffs/addons/aimeshrmel/aimesh.sh desinstalar
```

## Aviso

Projeto pessoal **não oficial**. *AiMesh*, *ASUS* e *Asuswrt-Merlin* são marcas dos respetivos proprietários; este addon não está afiliado. Usa por tua conta e risco.

---

<p align="center"><sub>DIAZGZA · parte de <a href="https://github.com/DIAZGZA/asus_scripts-rmel">asus_scripts-rmel</a></sub></p>
