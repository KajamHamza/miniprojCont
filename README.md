# NotesApp - Automated Kubernetes Deployment

**Author:** Hamza  
**Date:** November 28, 2025

## 1. Introduction

NotesApp is a 3-tier web application for taking notes, automatically deployed on a local Kubernetes cluster (Minikube). This project demonstrates a complete DevOps pipeline using modern containerization and Infrastructure as Code (IaC) tools. The entire deployment process, from tool installation to application launch, is orchestrated by a single Ansible playbook.

## 2. Features

-   **3-Tier Architecture**: Frontend (Nginx), Backend (Flask), and Database (PostgreSQL).
-   **Automated Deployment**: One-click setup using Ansible.
-   **Infrastructure as Code**: Kubernetes resources managed via Terraform.
-   **Local Kubernetes**: Orchestration with Minikube.
-   **External Access**: Ingress Controller and MetalLB for realistic network exposure.
-   **Persistence**: PostgreSQL data persistence using PersistentVolumeClaims (PVC).

## 3. Prerequisites

Before running the deployment, ensure you have:

-   **OS**: Ubuntu VM (or similar Debian-based Linux distribution).
-   **User**: A user with `sudo` privileges.
-   **Internet Connection**: Required to download tools and Docker images.

## 4. Installation & Deployment

The entire deployment is automated. Follow these steps to deploy the application:

1.  **Clone the Repository**:
    ```bash
    git clone <repository_url>
    cd miniprojCont
    ```

2.  **Run the Ansible Playbook**:
    Navigate to the `ansible` directory and execute the playbook:
    ```bash
    cd ansible
    ansible-playbook site.yml
    ```
    *Note: You might need to install Ansible first if it's not already on your system (`sudo apt update && sudo apt install -y ansible`).*

3.  **Wait for Completion**:
    The playbook will:
    -   Install Docker, Minikube, Kubectl, and Terraform.
    -   Start the Minikube cluster.
    -   Build Docker images for Frontend and Backend.
    -   Deploy infrastructure using Terraform.
    -   Display the final access URL.

## 5. Architecture

The application follows a classic 3-tier architecture:

| Component | Technology | Port | Description |
| :--- | :--- | :--- | :--- |
| **Frontend** | Nginx | 80 | Serves the HTML/JS interface. |
| **Backend** | Python Flask | 5000 | REST API (`/notes`, `/add`, `/delete`). |
| **Database** | PostgreSQL | 5432 | Persistent storage for notes. |

### Kubernetes Resources
-   **Deployments**: Manages replicas for Frontend, API, and DB.
-   **Services**: ClusterIP services for internal communication.
-   **Ingress**: Nginx Ingress Controller routing traffic from `http://notes.<VM_IP>.nip.io` to the frontend service.
-   **PVC**: 1Gi PersistentVolumeClaim for database storage.

## 6. Usage

Once the deployment is complete, the playbook will output a URL.

**Access URL**: `http://notes.<YOUR_VM_IP>.nip.io`

1.  Open the URL in your browser.
2.  **Add Note**: Type a note and click "Add".
3.  **View Notes**: See the list of saved notes.
4.  **Delete Note**: Click the delete button next to a note.

### Troubleshooting
If the URL is not accessible:
-   Check if all pods are running: `kubectl get pods`
-   Verify Ingress status: `kubectl get ingress`
-   Alternative access via port-forwarding:
    ```bash
    kubectl port-forward service/notes-frontend 9090:80
    ```
    Then access `http://localhost:9090`.

## 7. Project Structure

```
miniprojCont/
├── ansible/
│   └── site.yml        # Main automation playbook
├── terraform/
│   └── main.tf         # Kubernetes infrastructure definition
├── notes-app/          # Source code
│   ├── frontend/       # Nginx static files
│   └── backend/        # Flask API code
├── rapport.md          # Project report
└── README.md           # This file
```
