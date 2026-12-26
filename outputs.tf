output "who_am_i" {
  value = data.aws_caller_identity.me.arn
}

output "app_private_ip" {
  value = aws_instance.app.private_ip
}
