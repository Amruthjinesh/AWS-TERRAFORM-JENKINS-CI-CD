variable "region" {
  default = "eu-west-2"
}

variable "vpc_id" {
  default = "vpc-0595ca964bccbda24"
}

variable "subnet_id" {
  default = "subnet-088a57fd8f68a280d"
}

variable "instance_type" {
  default = "t3.micro"
}

variable "key_name" {
  default = "capstone-key"
}

variable "agent_cidr" {
  default = "172.31.35.213/32"
}

variable "vpc_cidr" {
  default = "172.31.0.0/16"
}
