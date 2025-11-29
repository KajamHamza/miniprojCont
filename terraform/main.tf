terraform {
  required_providers {
    kubernetes = {
      source = "hashicorp/kubernetes"
      version = ">= 2.0.0"
    }
  }
}

provider "kubernetes" {
  config_path = "~/.kube/config"
}

# Database
resource "kubernetes_persistent_volume_claim" "db_pvc" {
  metadata {
    name = "postgres-pvc"
  }
  spec {
    access_modes = ["ReadWriteOnce"]
    resources {
      requests = {
        storage = "1Gi"
      }
    }
  }
}

resource "kubernetes_deployment" "db" {
  metadata {
    name = "notes-db"
    labels = {
      app = "notes-db"
    }
  }
  spec {
    replicas = 1
    selector {
      match_labels = {
        app = "notes-db"
      }
    }
    template {
      metadata {
        labels = {
          app = "notes-db"
        }
      }
      spec {
        container {
          image = "postgres:13"
          name  = "postgres"
          env {
            name  = "POSTGRES_USER"
            value = "postgres"
          }
          env {
            name  = "POSTGRES_PASSWORD"
            value = "password"
          }
          env {
            name  = "POSTGRES_DB"
            value = "notesdb"
          }
          volume_mount {
            name       = "postgres-storage"
            mount_path = "/var/lib/postgresql/data"
          }
        }
        volume {
          name = "postgres-storage"
          persistent_volume_claim {
            claim_name = kubernetes_persistent_volume_claim.db_pvc.metadata.0.name
          }
        }
      }
    }
  }
}

resource "kubernetes_service" "db" {
  metadata {
    name = "notes-db"
  }
  spec {
    selector = {
      app = "notes-db"
    }
    port {
      port        = 5432
      target_port = 5432
    }
  }
}

# Backend
resource "kubernetes_deployment" "backend" {
  metadata {
    name = "notes-api"
    labels = {
      app = "notes-api"
    }
  }
  spec {
    replicas = 1
    selector {
      match_labels = {
        app = "notes-api"
      }
    }
    template {
      metadata {
        labels = {
          app = "notes-api"
        }
      }
      spec {
        container {
          image = "notes-api:latest"
          name  = "notes-api"
          image_pull_policy = "Never" # Use local image
          env {
            name  = "DB_HOST"
            value = "notes-db"
          }
          env {
            name  = "DB_NAME"
            value = "notesdb"
          }
          env {
            name  = "DB_USER"
            value = "postgres"
          }
          env {
            name  = "DB_PASSWORD"
            value = "password"
          }
        }
      }
    }
  }
}

resource "kubernetes_service" "backend" {
  metadata {
    name = "notes-api"
  }
  spec {
    selector = {
      app = "notes-api"
    }
    port {
      port        = 5000
      target_port = 5000
    }
  }
}

# Frontend
resource "kubernetes_deployment" "frontend" {
  metadata {
    name = "notes-frontend"
    labels = {
      app = "notes-frontend"
    }
  }
  spec {
    replicas = 1
    selector {
      match_labels = {
        app = "notes-frontend"
      }
    }
    template {
      metadata {
        labels = {
          app = "notes-frontend"
        }
      }
      spec {
        container {
          image = "notes-frontend:latest"
          name  = "notes-frontend"
          image_pull_policy = "Never" # Use local image
          port {
            container_port = 80
          }
        }
      }
    }
  }
}

resource "kubernetes_service" "frontend" {
  metadata {
    name = "notes-frontend"
  }
  spec {
    selector = {
      app = "notes-frontend"
    }
    port {
      port        = 80
      target_port = 80
    }
    type = "ClusterIP"
  }
}

# Ingress
resource "kubernetes_ingress_v1" "ingress" {
  metadata {
    name = "notes-ingress"
    annotations = {
      "nginx.ingress.kubernetes.io/rewrite-target" = "/"
    }
  }
  spec {
    rule {
      host = "notes.192.168.49.2.nip.io" # Placeholder, will be dynamic in Ansible or manual
      http {
        path {
          path = "/"
          path_type = "Prefix"
          backend {
            service {
              name = "notes-frontend"
              port {
                number = 80
              }
            }
          }
        }
      }
    }
  }
}
