#!/usr/bin/env bash
# TP 29 : RabbitMQ (Management) avec Docker + Exchange/Queue/Binding + Publish/Consume
# Source : https://mliaedu.toubkalit.com/student/courses/7/labs/279

# Étape 2 — Télécharger l’image (docker pull)
docker pull rabbitmq:3.12.9-management

# Étape 3 — Lancer le conteneur (docker run)
docker run -d --hostname rabbit --name rabbit-server -p 15672:15672 -p 5672:5672 rabbitmq:3.12.9-management
