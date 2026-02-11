# ☁️ Minha VPN Pessoal & Acesso Remoto

Este projeto implementa uma **VPN Pessoal** utilizando [WireGuard](https://www.wireguard.com/) hospedado na nuvem (AWS Lightsail), permitindo **Acesso Remoto Seguro** ao computador de casa através do **iPhone** (via 4G/Wi-Fi público).

## 🚀 Tecnologias Usadas
- **Cloud:** AWS Lightsail (Ubuntu 22.04 LTS)
- **VPN:** WireGuard (via [wg-easy](https://github.com/wg-easy/wg-easy))
- **Containerização:** Docker & Docker Compose
- **Cliente Mobile:** WireGuard for iOS + Windows App (antigo Remote Desktop)

---

## 🛠️ Passo 1: Infraestrutura na Nuvem (AWS)

1.  Crie uma instância no **AWS Lightsail**:
    - **Região:** EUA (mais barato, ~$3.50/mês) ou São Paulo (menor latência).
    - **SO:** Ubuntu 22.04 LTS.
    - **Plano:** $3.50 USD (512MB RAM, 1 vCPU).

2.  **Configurar Firewall (Networking):**
    Adicione as seguintes regras de entrada (Inbound Rules) no painel do Lightsail:
    - `UDP 51820` (WireGuard Tunnel)
    - `TCP 51821` (Web Admin UI)

---

## ⚙️ Passo 2: Instalação Automática

Acesse o terminal da sua instância (SSH) e execute o seguinte comando para instalar Docker, WireGuard e subir o serviço:

```bash
# Script de Instalação Rápida
curl -sSL https://get.docker.com | sh && \
sudo usermod -aG docker ubuntu && \
mkdir vpn && cd vpn && \

# DEFINA SUA SENHA E IP ABAIXO ANTES DE RODAR
export PUBLIC_IP=$(curl -s ifconfig.me)
export MEU_HASH='$2a$12$...' # Gere um hash bcrypt para sua senha 'admin'

cat <<EOF > docker-compose.yml
version: "3.8"
services:
  wg-easy:
    environment:
      - WG_HOST=\$PUBLIC_IP
      - PASSWORD_HASH=\$MEU_HASH
      - WG_PORT=51820
      - WG_DEFAULT_ADDRESS=10.8.0.x
      - WG_DEFAULT_DNS=1.1.1.1
    image: ghcr.io/wg-easy/wg-easy
    container_name: wg-easy
    restart: unless-stopped
    cap_add:
      - NET_ADMIN
      - SYS_MODULE
    sysctls:
      - net.ipv4.ip_forward=1
      - net.ipv4.conf.all.src_valid_mark=1
    volumes:
      - ~/.wg-easy:/etc/wireguard
    ports:
      - "51820:51820/udp"
      - "51821:51821/tcp"
EOF

sudo docker compose up -d
```

---

## 📱 Passo 3: Configurar Clientes

### 1. Acessar Painel Web
- Abra no navegador: `http://SEU_IP_AWS:51821`
- Senha: A que você definiu no hash.

### 2. Conectar iPhone
- Crie um cliente chamado `iPhone`.
- Escaneie o **QR Code** com o app **WireGuard** no iOS.
- Ative a VPN.

### 3. Conectar PC (Windows)
- Crie um cliente chamado `PC-Casa`.
- Baixe o arquivo `.conf`.
- Importe no app **WireGuard para Windows**.
- Ative a VPN.

---

## 🖥️ Passo 4: Acesso Remoto (RDP)

Com a VPN ligada nos dois dispositivos:

1.  No painel web, veja o IP do cliente `PC-Casa` (ex: `10.8.0.2`).
2.  No iPhone, abra o app **Windows App**.
3.  Adicione um PC com o IP `10.8.0.2`.
4.  User/Senha: Seu usuário e senha do Windows.
5.  **Conecte e use seu PC de qualquer lugar!** 🌍

---
*Projeto pessoal para estudos de redes e cloud.*
