
variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "onpk-final"
}

variable "vpc_cidr" {
  description = "IP range of our VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  description = "IP range of our public subnet"
  type        = string
  default     = "10.0.1.0/24"
}

variable "availability_zone" {
  description = "AWS availability zone"
  type        = string
  default     = "eu-north-1a"
}

variable "my_ip" {
  description = "My public IP address"
  type        = string
}


variable "public_key_path" {
  description = "Path to local SSH public key"
  type        = string
  default     = "~/.ssh/aws-onpk-project.pub"
}

variable "instance_type" {
  description = "EC2 instance type"
  type        = string
  default     = "c7i-flex.large"
}