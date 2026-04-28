output "lb_public_ip" {
  description = "Public IP of load balancer"
  value       = aws_instance.lb.public_ip
}

output "lb_private_ip" {
  description = "Private IP of load balancer"
  value       = aws_instance.lb.private_ip
}

output "web_private_ips" {
  description = "Private IPs of web servers"
  value       = aws_instance.web[*].private_ip
}

output "nfs_private_ip" {
  description = "Private IP of NFS server"
  value       = aws_instance.nfs.private_ip
}

output "nfs_volume_id" {
  description = "EBS volume ID attached to NFS server"
  value       = aws_ebs_volume.nfs_data.id
}