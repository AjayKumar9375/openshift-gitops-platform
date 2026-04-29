output "vpc_id" {
  description = "Demo VPC ID."
  value       = aws_vpc.devops_lab.id
}

output "public_subnet_id" {
  description = "Demo public subnet ID."
  value       = aws_subnet.public.id
}

output "helper_security_group_id" {
  description = "Security group ID for the optional helper node."
  value       = aws_security_group.helper_node.id
}

output "helper_public_ip" {
  description = "Public IP of the optional helper node when create_helper_node is true."
  value       = try(aws_instance.openshift_helper[0].public_ip, null)
}
