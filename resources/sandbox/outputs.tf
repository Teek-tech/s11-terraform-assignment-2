output "vpc_id" {
  value = module.vpc.vpc_id
}

output "public_instance_ip" {
  value = module.ec2_instances.public_instance_public_ip
}

output "private_instance_ip" {
  value = module.ec2_instances.private_instance_private_ip
}

output "bastion_ssh_command" {
  value = "ssh -i sshLinux.pem ec2-user@${module.ec2_instances.public_instance_public_ip}"
}

output "s3_bucket_name" {
  value = module.s3_bucket.bucket_name
}