# Rapport de Projet - Déploiement de NotesApp sur Kubernetes

**Étudiant :** Hamza  
**Date :** 28 Novembre 2025  
**Objectif :** Déploiement automatisé d'une application web 3-tiers sur Kubernetes via Minikube

---

## 1. Introduction

Ce projet consiste à déployer automatiquement une application web de prise de notes (NotesApp) sur un cluster Kubernetes local (Minikube) en utilisant des outils modernes de conteneurisation et d'Infrastructure as Code (IaC). L'ensemble du processus, de l'installation des outils au déploiement final, est orchestré par un seul playbook Ansible.

---

## 2. Rôles des Outils Utilisés

### 2.1 Docker
**Rôle :** Conteneurisation  
**Utilisation :** Docker permet de packager l'application et ses dépendances dans des conteneurs isolés. Dans ce projet, Docker est utilisé pour :
- Construire les images du frontend (Nginx) et du backend (Flask)
- Garantir la portabilité et la reproductibilité de l'environnement

### 2.2 Minikube
**Rôle :** Cluster Kubernetes local  
**Utilisation :** Minikube crée un cluster Kubernetes monopartite sur la machine locale, permettant de :
- Orchestrer les conteneurs Docker
- Tester les déploiements Kubernetes en local
- Fournir les add-ons (Ingress, MetalLB) pour l'exposition réseau

### 2.3 Kubectl
**Rôle :** Client de gestion Kubernetes  
**Utilisation :** Kubectl est l'interface en ligne de commande pour interagir avec le cluster :
- Déployer et gérer les ressources Kubernetes
- Inspecter l'état des pods, services, et ingress
- Effectuer le port-forwarding pour accéder aux services

### 2.4 Terraform
**Rôle :** Infrastructure as Code (IaC)  
**Utilisation :** Terraform permet de définir et déployer l'infrastructure Kubernetes de manière déclarative :
- Créer les Deployments (Frontend, Backend, Database)
- Configurer les Services (ClusterIP pour communication interne)
- Définir les ressources Ingress pour l'exposition externe
- Gérer les PersistentVolumeClaims pour la persistance des données PostgreSQL

### 2.5 Ansible
**Rôle :** Automatisation du déploiement  
**Utilisation :** Ansible orchestre toute la chaîne de déploiement via un playbook unique (`site.yml`) :
- Installation de tous les outils nécessaires (Docker, kubectl, Minikube, Terraform)
- Démarrage et configuration du cluster Minikube
- Build et chargement des images Docker
- Exécution de Terraform pour déployer l'application

### 2.6 MetalLB
**Rôle :** Load Balancer pour Minikube  
**Utilisation :** MetalLB fournit une IP externe aux services de type LoadBalancer dans l'environnement Minikube local.

### 2.7 NGINX Ingress Controller
**Rôle :** Routage HTTP  
**Utilisation :** L'Ingress Controller route le trafic HTTP externe vers les services internes du cluster, permettant d'accéder à l'application via une URL lisible (http://notes.192.168.49.2.nip.io).

### 2.8 nip.io
**Rôle :** DNS dynamique  
**Utilisation :** nip.io permet de créer un nom de domaine basé sur l'IP sans configuration DNS. Par exemple, `notes.192.168.49.2.nip.io` pointe automatiquement vers `192.168.49.2`.

---

## 3. Architecture de l'Application

### 3.1 Architecture 3-Tiers

L'application NotesApp suit une architecture classique à 3 couches :

```
┌─────────────────────────────────────────────────────────┐
│                     UTILISATEUR                         │
└────────────────────┬────────────────────────────────────┘
                     │
                     │ HTTP
                     ▼
┌─────────────────────────────────────────────────────────┐
│              NGINX INGRESS CONTROLLER                   │
│        (http://notes.192.168.49.2.nip.io)              │
└────────────────────┬────────────────────────────────────┘
                     │
                     ▼
┌─────────────────────────────────────────────────────────┐
│                  FRONTEND (Nginx)                       │
│  - Interface HTML/JS                                    │
│  - Port 80                                              │
│  - Image: notes-frontend:latest                         │
└────────────────────┬────────────────────────────────────┘
                     │
                     │ /api/*
                     ▼
┌─────────────────────────────────────────────────────────┐
│                 BACKEND (Flask API)                     │
│  - REST API Python                                      │
│  - Routes: /notes, /add, /delete                        │
│  - Port 5000                                            │
│  - Image: notes-api:latest                              │
└────────────────────┬────────────────────────────────────┘
                     │
                     │ PostgreSQL Protocol
                     ▼
┌─────────────────────────────────────────────────────────┐
│              BASE DE DONNÉES (PostgreSQL)               │
│  - Stockage persistant des notes                        │
│  - Port 5432                                            │
│  - Image: postgres:13                                   │
│  - Volume: PersistentVolumeClaim (1Gi)                  │
└─────────────────────────────────────────────────────────┘
```

### 3.2 Ressources Kubernetes Déployées

| Ressource | Nom | Type | Description |
|-----------|-----|------|-------------|
| **Deployment** | notes-frontend | Deployment | 1 réplica Nginx servant l'interface web |
| **Service** | notes-frontend | ClusterIP | Expose le frontend en interne (port 80) |
| **Deployment** | notes-api | Deployment | 1 réplica Flask API |
| **Service** | notes-api | ClusterIP | Expose l'API en interne (port 5000) |
| **Deployment** | notes-db | Deployment | 1 réplica PostgreSQL |
| **Service** | notes-db | ClusterIP | Expose la DB en interne (port 5432) |
| **PVC** | postgres-pvc | PersistentVolumeClaim | 1Gi de stockage pour PostgreSQL |
| **Ingress** | notes-ingress | Ingress | Route externe vers notes-frontend |

---

## 4. Étapes Automatisées par Ansible

Le playbook `site.yml` exécute les étapes suivantes de manière automatique :

### Étape 1 : Préparation du Système
- Mise à jour du cache APT
- Installation des dépendances de base (curl, git, docker.io)

### Étape 2 : Installation des Outils
- **kubectl** : Téléchargement de la dernière version stable via `get_url`
- **Minikube** : Téléchargement et installation dans `/usr/local/bin`
- **Terraform** : Ajout du dépôt HashiCorp et installation via APT

### Étape 3 : Démarrage du Cluster Kubernetes
- Démarrage de Minikube avec le driver Docker
- Activation des add-ons Ingress et MetalLB

### Étape 4 : Build des Images Docker
- Construction de l'image `notes-api:latest` depuis le code backend
- Construction de l'image `notes-frontend:latest` depuis le code frontend
- Chargement des images dans le cache Minikube

### Étape 5 : Déploiement via Terraform
- Initialisation de Terraform (`terraform init`)
- Application des manifests Kubernetes (`terraform apply`)
- Création automatique de tous les Deployments, Services, PVC et Ingress

### Étape 6 : Affichage de l'URL d'Accès
- Récupération de l'IP Minikube
- Affichage du lien final : `http://notes.<IP>.nip.io`

---

## 5. Vérifications Finales

### 5.1 Vérification des Pods

**Commande :**
```bash
kubectl get pods
```

**Résultat attendu :**
```
NAME                              READY   STATUS    RESTARTS   AGE
notes-api-xxxx                    1/1     Running   0          5m
notes-db-xxxx                     1/1     Running   0          5m
notes-frontend-xxxx               1/1     Running   0          5m
```

**Analyse :** Les 3 pods doivent être dans l'état `Running` avec le statut `READY 1/1`, indiquant que les conteneurs sont opérationnels.

---

### 5.2 Vérification des Services

**Commande :**
```bash
kubectl get services
```

**Résultat attendu :**
```
NAME             TYPE        CLUSTER-IP       EXTERNAL-IP   PORT(S)    AGE
notes-api        ClusterIP   10.96.xxx.xxx    <none>        5000/TCP   5m
notes-db         ClusterIP   10.96.xxx.xxx    <none>        5432/TCP   5m
notes-frontend   ClusterIP   10.96.xxx.xxx    <none>        80/TCP     5m
```

**Analyse :** Les services doivent avoir des CLUSTER-IP assignées, permettant la communication interne entre les pods.

---

### 5.3 Vérification de l'Ingress

**Commande :**
```bash
kubectl get ingress
```

**Résultat attendu :**
```
NAME            CLASS   HOSTS                        ADDRESS          PORTS   AGE
notes-ingress   nginx   notes.192.168.49.2.nip.io    192.168.49.2     80      5m
```

**Analyse :** L'Ingress doit avoir une ADDRESS correspondant à l'IP Minikube et router le trafic vers le frontend.

---

### 5.4 Vérification du PersistentVolumeClaim

**Commande :**
```bash
kubectl get pvc
```

**Résultat attendu :**
```
NAME           STATUS   VOLUME                                     CAPACITY   ACCESS MODES   AGE
postgres-pvc   Bound    pvc-xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx   1Gi        RWO            5m
```

**Analyse :** Le PVC doit être dans l'état `Bound`, garantissant que PostgreSQL a un volume persistant.

---

### 5.5 Test d'Accès à l'Application

#### Option 1 : Via Ingress (Méthode Recommandée)
**URL :** `http://notes.192.168.49.2.nip.io`

Ouvrir cette URL dans un navigateur. L'interface de NotesApp doit s'afficher, permettant de :
- Créer une nouvelle note
- Afficher la liste des notes
- Supprimer une note

#### Option 2 : Via Port-Forwarding (Alternative)
Si l'Ingress ne fonctionne pas (problème de réseau ou WSL), utiliser :
```bash
kubectl port-forward service/notes-frontend 9090:80
```
Puis accéder à `http://localhost:9090`

---

## 6. Conclusion

Ce projet démontre une maîtrise complète de la chaîne DevOps moderne :
- **Conteneurisation** avec Docker
- **Orchestration** avec Kubernetes (Minikube)
- **Infrastructure as Code** avec Terraform
- **Automatisation** avec Ansible

L'ensemble du déploiement, de l'installation des outils au déploiement de l'application, est réalisé par un seul playbook Ansible (`site.yml`), répondant ainsi aux exigences du projet.

L'application est accessible via Ingress et fonctionne correctement avec les 3 tiers (Frontend, Backend, Database) communiquant entre eux de manière sécurisée et isolée.

---

## 7. Livrables

✅ **Code source complet** : Disponible dans le dépôt Git  
✅ **Playbook Ansible** : `ansible/site.yml` - Fonctionnel et testé  
✅ **Infrastructure Terraform** : `terraform/main.tf` - Déploie toutes les ressources Kubernetes  
✅ **Application opérationnelle** : Accessible via `http://notes.192.168.49.2.nip.io`  
✅ **Rapport PDF** : Ce document expliquant l'architecture et les vérifications
