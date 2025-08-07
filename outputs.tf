# Jumpbox outputs
output "jumpbox_instance_id" {
  description = "ID of the jumpbox instance"
  value       = module.jumpbox.id
}

output "jumpbox_public_ip" {
  description = "Public IP of the jumpbox instance"
  value       = module.jumpbox.public_ip
}

# Kubernetes server outputs
output "kubernetes_server_instance_id" {
  description = "ID of the Kubernetes server instance"
  value       = module.kubernetes_server.id
}

output "kubernetes_server_public_ip" {
  description = "Public IP of the Kubernetes server instance"
  value       = module.kubernetes_server.public_ip
}

# Kubernetes worker nodes outputs
output "kubernetes_node_0_instance_id" {
  description = "ID of the Kubernetes worker node 0"
  value       = module.kubernetes_node_0.id
}

output "kubernetes_node_0_public_ip" {
  description = "Public IP of the Kubernetes worker node 0"
  value       = module.kubernetes_node_0.public_ip
}

output "kubernetes_node_1_instance_id" {
  description = "ID of the Kubernetes worker node 1"
  value       = module.kubernetes_node_1.id
}

output "kubernetes_node_1_public_ip" {
  description = "Public IP of the Kubernetes worker node 1"
  value       = module.kubernetes_node_1.public_ip
}

# Summary output
output "all_instances" {
  description = "Summary of all provisioned instances"
  value = {
    jumpbox = {
      id        = module.jumpbox.id
      public_ip = module.jumpbox.public_ip
      private_ip = module.jumpbox.private_ip
      role      = "administration"
    }
    kubernetes_server = {
      id        = module.kubernetes_server.id
      public_ip = module.kubernetes_server.public_ip
      private_ip = module.kubernetes_server.private_ip
      role      = "kubernetes-server"
    }
    kubernetes_node_0 = {
      id        = module.kubernetes_node_0.id
      public_ip = module.kubernetes_node_0.public_ip
      private_ip = module.kubernetes_node_0.private_ip
      role      = "kubernetes-worker"
    }
    kubernetes_node_1 = {
      id        = module.kubernetes_node_1.id
      public_ip = module.kubernetes_node_1.public_ip
      private_ip = module.kubernetes_node_1.private_ip
      role      = "kubernetes-worker"
    }
  }
} 