# REQUIRED: set your AWS region
variable "aws_region" {
  type = string
}

# REQUIRED: set your cluster name
variable "cluster_name" {
  type    = string
  default = "llm-eks-cluster"
}

variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "node_instance_type" {
  type    = string
  default = "t3.xlarge"
}

variable "node_desired_count" {
  type    = number
  default = 2
}
