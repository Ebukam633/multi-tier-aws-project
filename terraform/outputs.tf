output "cluster_name" {
  description = "EKS cluster name — use this to configure kubectl"
  value       = aws_eks_cluster.main.name
}

output "cluster_endpoint" {
  description = "EKS cluster API endpoint"
  value       = aws_eks_cluster.main.endpoint
}

output "db_endpoint" {
  description = "RDS database endpoint — use this in your app config"
  value       = aws_db_instance.main.address
  sensitive   = true
}

output "db_port" {
  description = "RDS database port"
  value       = aws_db_instance.main.port
}

output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.main.id
}

output "configure_kubectl" {
  description = "Run this command to configure kubectl after apply"
  value       = "aws eks update-kubeconfig --name ${aws_eks_cluster.main.name} --region ${var.region}"
}
