Mini Projet : Déploiement d’une Application Conteneurisée sur Kubernetes
Objectifs :
Ce mini-projet a pour objectif de mettre en œuvre la conteneurisation, l’orchestration et
l’automatisation d’un déploiement complet sur une VM Ubuntu. Vous allez construire et
déployer une application web 3-tiers ‘NotesApp’, orchestrée sur Kubernetes via Minikube. Tous
les outils nécessaires (Docker, Minikube, Terraform, kubectl, Helm) ainsi que le déploiement de
l’application sont automatisés par un seul fichier Ansible.”
L’objectif final est de lancer un seul playbook Ansible, qui :
• installe Docker, Minikube, Terraform, Helm, kubectl,
• configure MetalLB + Ingress,
• déploie une application web “NotesApp” sur le cluster Kubernetes,
• et expose automatiquement l’application sur une URL du type :
http://notes.<VM_IP>.nip.io

Les étudiants partent d’une VM Ubuntu vierge et construisent progressivement une plateforme
complète :
• Docker pour la conteneurisation,
• Minikube (Kubernetes) pour l’orchestration,
• MetalLB + NGINX Ingress pour l’accès réseau externe,
• Terraform pour le déploiement Infrastructure as Code,
• Ansible pour l’installation et la configuration automatique,
• (Optionnel) GitLab CI/CD pour automatiser le pipeline build → push → deploy.
✓ L’étudiant code et conteneurise les services.
✓ Il pousse les images vers GitLab.
✓ Terraform applique les manifests sur le cluster Kubernetes (provisionné automatiquement
par Ansible).
✓ L’application est exposée via Ingress (nom DNS généré avec nip.io).
➢ Description de l’application : “NotesApp”
Une petite application web de prise de notes avec 3 couches :
Couche Description Conteneur
Frontend Interface simple HTML/JS hébergée sur Nginx notes-frontend
API Backend API REST (Flask Python) : routes /notes, /add,

/delete

notes-api

Base de
données

PostgreSQL avec persistance volume notes-db

➢ Outils utilisés et rôles

2

Pr.EL MENDILI

Outil Rôle principal
Docker / Docker Compose Conteneurisation et tests locaux
Ansible Automatisation de l’installation et configuration (VM →

cluster prêt)

Minikube (K8s local) Cluster d’orchestration
MetalLB Fournir une IP publique (LoadBalancer)
NGINX Ingress Controller Routage HTTP vers les services internes
Terraform Déploiement “Infrastructure as Code” sur le cluster
nip.io DNS dynamique basé sur IP (aucune config DNS requise)
(Optionnel : GitLab CI/CD) Pipeline build → push → deploy automatique
➢ Étapes exécutées automatiquement par le Playbook Ansible global
Étape Description Objectif
1 Installation des outils de base (curl, jq,
unzip, git)

Préparer le système
2 Installation de Docker Exécution des conteneurs
3 Installation de kubectl Gestion du cluster
4 Installation de Minikube Création du cluster Kubernetes local
5 Installation de Terraform et Helm Gestion IaC et déploiement K8s
6 Activation d’Ingress & MetalLB Exposition de l’application
7 Application des fichiers Terraform Création namespace, Deployments,

Services, Ingress

8 Déploiement automatique de l’app (API +
Front + DB)

Application en production locale

9 Récupération et affichage de l’URL
publique

Test final du déploiement

➢ Fonctionnement du playbook unique (site.yml)
Le fichier site.yml orchestre toute la chaîne :
• installe tous les outils,
• crée le cluster,
• configure les add-ons,
• applique Terraform,
• et affiche le lien d’accès.
Livrables demandés
1. Le repo Git complet (Ansible + Terraform + code de l’app).
2. Le playbook Ansible global fonctionnel.
3. Une capture du navigateur montrant l’app accessible via Ingress (http://notes.<ip>.nip.io).
4. Un rapport PDF expliquant :
o les rôles des outils,

3

Pr.EL MENDILI

o l’architecture,
o les étapes automatisées,
o les vérifications finales (pods/services/ingress).