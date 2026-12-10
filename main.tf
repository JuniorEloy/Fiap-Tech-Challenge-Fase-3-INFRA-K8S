# ------------------------------------------------------------------------------
# 1. Rede (VPC Default e Subnets compatíveis com EKS)
# ------------------------------------------------------------------------------
data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "eks_supported" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }

  # O EKS na us-east-1 não suporta subnets na AZ us-east-1e
  filter {
    name   = "availability-zone"
    values = ["us-east-1a", "us-east-1b", "us-east-1c"]
  }
}

# ------------------------------------------------------------------------------
# 2. IAM Role pré-existente do AWS Academy (LabRole)
# ------------------------------------------------------------------------------
data "aws_iam_role" "lab_role" {
  name = "LabRole"
}

# ------------------------------------------------------------------------------
# 3. Cluster EKS
# ------------------------------------------------------------------------------
resource "aws_eks_cluster" "main" {
  name     = "${var.project_name}-eks"
  version  = var.kubernetes_version
  role_arn = data.aws_iam_role.lab_role.arn

  vpc_config {
    subnet_ids              = data.aws_subnets.eks_supported.ids
    endpoint_public_access  = true
    endpoint_private_access = true
  }

  access_config {
    authentication_mode                         = "API_AND_CONFIG_MAP"
    bootstrap_cluster_creator_admin_permissions = true
  }
}

# ------------------------------------------------------------------------------
# 4. Managed Node Group (Escalável com instâncias EC2)
# ------------------------------------------------------------------------------
resource "aws_eks_node_group" "main" {
  cluster_name    = aws_eks_cluster.main.name
  node_group_name = "${var.project_name}-node-group"
  node_role_arn   = data.aws_iam_role.lab_role.arn
  subnet_ids      = data.aws_subnets.eks_supported.ids
  instance_types  = ["t3.small"]

  scaling_config {
    desired_size = 1
    max_size     = 2
    min_size     = 1
  }

  update_config {
    max_unavailable = 1
  }
}

# ------------------------------------------------------------------------------
# 5. Parameter Store (Integração com Repo da Aplicação e Repo do RDS)
# ------------------------------------------------------------------------------
resource "aws_ssm_parameter" "eks_cluster_name" {
  name        = "/${var.project_name}/eks/cluster_name"
  description = "Nome do cluster EKS para deploy via CI/CD"
  type        = "String"
  value       = aws_eks_cluster.main.name
  overwrite   = true
}

resource "aws_ssm_parameter" "eks_cluster_security_group_id" {
  name        = "/${var.project_name}/eks/cluster_security_group_id"
  description = "Security Group do cluster EKS para liberação no RDS"
  type        = "String"
  value       = aws_eks_cluster.main.vpc_config[0].cluster_security_group_id
  overwrite   = true
}