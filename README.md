# TP 29 : RabbitMQ (Management) avec Docker + Exchange/Queue/Binding + Publish/Consume

> **Source** : [MLIAEdu — Lab 279 (TP 29)](https://mliaedu.toubkalit.com/student/courses/7/labs/279)  
> **Cours** : Architecture Microservices : Conception, Déploiement et Orchestration  
> **Compétence associée** : Gestion de messages asynchrones avec RabbitMQ  
> **Durée estimée** : 45 min

Ce lab permet de découvrir le fonctionnement d’un broker de messages avec RabbitMQ : installation rapide via Docker (ou instance locale Windows), prise en main de l’interface Management, puis réalisation du cycle complet envoi → routage → stockage → lecture d’un message à travers les éléments clés (`exchange`, `queue`, `binding`).

> **Note d’exécution locale (Windows)** : Docker Desktop / WSL ne répondant pas sur ce poste, les manipulations et captures ci-dessous ont été réalisées sur l’installation locale Windows **RabbitMQ 4.4.1 / Erlang 27.3.4.21** (`rabbit_tp29@DESKTOP-6H2L375`) avec le plugin `rabbitmq_management` activé sur `http://localhost:15672` (port AMQP `5673`, le service Windows par défaut occupant `5672` sans plugin management). Les commandes Docker officielles du TP sont conservées dans [`commands.sh`](commands.sh).

---

## 📂 Structure du dossier

```text
Tp29/
├── README.md                                        # Documentation et captures d'exécution du TP 29
├── commands.sh                                      # Commandes Docker extraites des étapes 2 et 3
└── screenshots/                                     # Captures d'écran réelles RabbitMQ Management WebUI
    ├── 01_rabbitmq_overview.png                     # Tableau de bord Overview (RabbitMQ 4.4.1)
    ├── 02_exchanges_2iteExchange_created.png        # Création de l'exchange 2iteExchange (direct, Durable)
    ├── 03_queues_2iteQueue_created.png              # Création de la queue 2iteQueue (Classic, Durable)
    ├── 04_exchange_binding_2iteQueue.png            # Binding entre 2iteExchange et 2iteQueue
    ├── 05_publish_message_2iteExchange.png          # Publication du message + confirmation "Message published."
    ├── 06_queue_ready_messages.png                  # Vérification du message prêt (Ready: 1) dans 2iteQueue
    └── 07_queue_get_messages_payload.png            # Lecture du message (Get Message(s)) et payload affiché
```

---

## 1. Objectif *(Étape 1 / 15)*

Mettre en place RabbitMQ via Docker (image *management*), puis manipuler l’interface web pour créer un **exchange**, une **queue**, effectuer un **binding**, **publier** un message et **lire** les messages depuis la queue.

---

## 2. Prérequis *(Étape 2 / 15)*

- Docker installé (Docker Desktop sous Windows, ou Docker Engine sous Linux) — ou RabbitMQ installé localement sur Windows avec le plugin `rabbitmq_management`.
- Accès à Internet (pour télécharger l’image Docker).
- Navigateur web.

---

## 3. Étapes du TP & Captures d’Exécution Réelles

### Étape 1 — Identifier la bonne image Docker *(Étape 3 / 15)*
1. Ouvrir la page Docker Hub de RabbitMQ (objectif : repérer les tags disponibles).
2. Repérer le tag **`3.12.9-management`** (version stable utilisée).

### Étape 2 — Télécharger l’image (`docker pull`) *(Étape 4 / 15)*
Exécuter :
```bash
docker pull rabbitmq:3.12.9-management
```
> *Remarque* : le téléchargement peut prendre un peu de temps selon la connexion.

### Étape 3 — Lancer le conteneur (`docker run`) *(Étape 5 / 15)*
Exécuter :
```bash
docker run -d --hostname rabbit --name rabbit-server -p 15672:15672 -p 5672:5672 rabbitmq:3.12.9-management
```

Explication des paramètres :
- `-d` : exécution en arrière-plan (mode détaché).
- `--hostname rabbit` : nom d’hôte *interne* du serveur RabbitMQ.
- `--name rabbit-server` : nom du conteneur (visible dans Docker Desktop).
- `-p 15672:15672` : port UI (machine hôte → conteneur).
- `-p 5672:5672` : port broker AMQP (applications clientes → RabbitMQ).

### Étape 4 — Vérifier que le conteneur tourne *(Étape 6 / 15)*
1. Ouvrir Docker Desktop (ou vérifier les services/ports locaux sous Windows).
2. Vérifier que **`rabbit-server`** est en état **Running**.
3. Vérifier les ports exposés (`15672` pour l’interface Management WebUI et le port AMQP du broker).

### Étape 5 — Accéder à l’interface web *(Étape 7 / 15)*
1. Ouvrir le navigateur.
2. Accéder à : `http://localhost:15672`
3. S’authentifier avec :
   - **username** : `guest`
   - **password** : `guest`

> *Remarque* : l’utilisateur `guest` est généralement autorisé uniquement depuis **localhost**. Pour un accès distant, créer un utilisateur dédié (`Admin → Users`).

### Étape 6 — Comprendre la page d’accueil (`Overview`) *(Étape 8 / 15)*
Après connexion, la page **Overview** affiche :
- les compteurs (`Connections`, `Channels`, `Exchanges`, `Queues`, `Consumers`),
- l’état du nœud RabbitMQ (mémoire, descripteurs de fichiers, processus Erlang, uptime, etc.).

![Tableau de bord Overview RabbitMQ](screenshots/01_rabbitmq_overview.png)

### Étape 7 — Créer un Exchange : `2iteExchange` *(Étape 9 / 15)*
1. Aller dans l’onglet **Exchanges**.
2. Descendre vers **Add a new exchange**.
3. Renseigner :
   - **Name** : `2iteExchange`
   - **Type** : `direct`
   - **Durability** : `Durable`
   - Laisser le reste par défaut (`Auto delete: No`, `Internal: No`, `Arguments` vide), puis cliquer **Add exchange**.

![Création de l'exchange 2iteExchange](screenshots/02_exchanges_2iteExchange_created.png)

### Étape 8 — Ouvrir la page de l’exchange `2iteExchange` *(Étape 10 / 15)*
1. Dans la liste, cliquer sur **`2iteExchange`**.
2. Observer :
   - `Type` = `direct`
   - `durable` = `true`
   - sections : `Bindings`, `Publish message`, etc.

### Étape 9 — Créer une Queue : `2iteQueue` *(Étape 11 / 15)*
1. Aller dans **Queues and Streams**.
2. Dans **Add a new queue** :
   - **Type** : `Classic`
   - **Name** : `2iteQueue`
   - **Durability** : `Durable`
   - Cliquer **Add queue**.

![Création de la queue 2iteQueue](screenshots/03_queues_2iteQueue_created.png)

### Étape 10 — Faire le binding (lier l’exchange à la queue) *(Étape 12 / 15)*
Objectif : faire en sorte que l’exchange **`2iteExchange`** envoie des messages vers la queue **`2iteQueue`**.
1. Retourner dans **Exchanges** → cliquer **`2iteExchange`**.
2. Aller à la section **Bindings**.
3. Dans **Add binding from this exchange** :
   - **To queue** : sélectionner/saisir `2iteQueue`
   - **Routing key** : laisser vide (ou définir une clé).
   - Cliquer **Bind**.

![Binding entre 2iteExchange et 2iteQueue](screenshots/04_exchange_binding_2iteQueue.png)

> *Remarque (important pour un exchange `direct`)* :
> - Si **Routing key** est vide lors du binding, alors la publication doit se faire avec une **routing key vide** aussi.
> - Si une clé est définie (ex : `rk.2ite`), la même clé doit être utilisée lors de **Publish message**.

### Étape 11 — Publier un message dans l’exchange *(Étape 13 / 15)*
1. Toujours dans **Exchange: `2iteExchange`**.
2. Ouvrir **Publish message**.
3. Renseigner :
   - **Routing key** : vide (si binding vide) ou la clé choisie
   - **Payload** :
     ```text
     Hi I'm Oussama from RabbitMQ WebUI
     ```
   - **Payload encoding** : `String (default)`
4. Cliquer **Publish message** (confirmation affichée : `Message published.`).

![Publication du message dans 2iteExchange](screenshots/05_publish_message_2iteExchange.png)

### Étape 12 — Vérifier l’arrivée des messages dans la queue *(Étape 14 / 15)*
1. Aller dans **Queues and Streams**.
2. Cliquer sur **`2iteQueue`**.
3. Vérifier :
   - **Ready** > `0` (ici `Ready: 1`, `Total: 1`, `34 B`),
   - graphes (`Queued messages`, `Message rates`).

![Messages en attente dans 2iteQueue](screenshots/06_queue_ready_messages.png)

### Étape 13 — Lire un message (`Get messages`) *(Étape 15 / 15)*
1. Dans la page de **`2iteQueue`**, descendre à **Get messages**.
2. Paramètres typiques :
   - **Ack Mode** :
     - `Ack message` : consomme (supprime) le message.
     - `Nack message requeue true` : remet le message dans la queue (pratique pour tester sans vider).
   - **Encoding** : `Auto string / base64`
   - **Messages** : `1`
3. Cliquer **Get Message(s)**.
4. Observer le **Payload** affiché (`Hi I'm Oussama from RabbitMQ WebUI`, `Exchange: 2iteExchange`, `delivery_mode: 2`, `34 bytes`).

![Lecture du message depuis 2iteQueue](screenshots/07_queue_get_messages_payload.png)

> *Remarque* : l’interface indique que *“getting messages from a queue is a destructive action”*. Pour éviter de vider la queue pendant un test, utiliser **`Nack message requeue true`**.
