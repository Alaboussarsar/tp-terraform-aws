#!/bin/bash
set -e

# --- Serveur web = hote Docker pour l'application Flask + PostgreSQL ---
# L'app est livree via user-app.zip (Dockerfile + docker-compose.yml).
# On installe Docker au boot ; le deploiement se fait apres avoir copie le zip
# (voir deploy-app.sh / instructions).

# Attendre la sortie Internet (NAT) puis installer Docker
for i in $(seq 1 30); do
  curl -fsSL https://get.docker.com -o /tmp/get-docker.sh && break
  sleep 10
done

sh /tmp/get-docker.sh
usermod -aG docker ubuntu
systemctl enable docker
systemctl start docker
