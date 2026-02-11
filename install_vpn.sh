#!/bin/bash
# ==========================================
# Script de Instalação Automática da VPN Pessoal
# Roda em: Ubuntu 20.04 ou 22.04 (DigitalOcean/AWS Lightsail)
# ==========================================

echo "🔎 Detectando IP Público..."
PUBLIC_IP=$(curl -s ifconfig.me)
echo "✅ IP Detectado: $PUBLIC_IP"

echo "\n📦 Instalando Docker e Docker Compose..."
sudo apt update && sudo apt install -y curl docker.io docker-compose

echo "\n🛠️ Criando arquivo docker-compose.yml..."
cat <<EOF > docker-compose.yml
version: "3.8"
services:
  wg-easy:
    environment:
      # IP Público detectado automaticamente
      - WG_HOST=$PUBLIC_IP
      
      # Senha padrão: admin (Hash bcrypt)
      # ⚠️ Troque depois na UI se desejar
      - PASSWORD_HASH=$$2b$$10$$zq63TqI74BjA6A1MBqOvj.M2iY1Pq8Cpf82ghpR9AsEv9IlJapI9e
      
      # Configurações de Rede
      - WG_PORT=51820
      - WG_DEFAULT_ADDRESS=10.8.0.x
      - WG_DEFAULT_DNS=1.1.1.1
      - WG_MTU=1420
      - WG_ALLOWED_IPS=10.8.0.0/24 # Permite acessar apenas a VPN
      # Se quiser rotear TODA a internet pelo túnel, mude para: 0.0.0.0/0
      # Mas cuidado com custos de transferência na AWS!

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

echo "\n🚀 Iniciando container WireGuard..."
sudo docker-compose up -d

echo "\n=============================================="
echo "🎉 VPN INSTALADA COM SUCESSO!"
echo "➡️  Acesse agora no navegador: http://$PUBLIC_IP:51821"
echo "🔑 Senha padrão: admin"
echo "=============================================="
