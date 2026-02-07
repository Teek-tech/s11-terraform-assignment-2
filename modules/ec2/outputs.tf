output "public_instance_public_ip" {
  value = aws_instance.bastion.public_ip
}

output "private_instance_private_ip" {
  value = aws_instance.private.private_ip
}

output "bastion_security_group_id" {
  value = aws_security_group.bastion_sg.id
}

output "private_security_group_id" {
  value = aws_security_group.private_sg.id
}