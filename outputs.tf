output "cluster_name" {
  description = "Nome do cluster EKS criado"
  value       = aws_eks_cluster.main.name
}

output "cluster_endpoint" {
  description = "Endpoint da API do Kubernetes"
  value       = aws_eks_cluster.main.endpoint
}

output "cluster_security_group_id" {
  description = "Security Group criado automaticamente pelo EKS para os nós"
  value       = aws_eks_cluster.main.vpc_config[0].cluster_security_group_id
}

output "ssm_parameter_cluster_name" {
  description = "Caminho no Parameter Store com o nome do cluster"
  value       = aws_ssm_parameter.eks_cluster_name.name
}