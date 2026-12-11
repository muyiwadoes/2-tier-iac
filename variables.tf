# VPC
variable "vpc_name" {}
variable "vpc_cidr" {}
variable "igw_name" {}
variable "public_cidr1" {}
variable "public_subnet1" {}
variable "public_cidr2" {}
variable "public_subnet2" {}
variable "private_cidr1" {}
variable "private_subnet1" {}
variable "private_cidr2" {}
variable "private_subnet2" {}
variable "eip_name1" {}
variable "eip_name2" {}
variable "ngw_name1" {}
variable "ngw_name2" {}
variable "public_rt_name1" {}
variable "public_rt_name2" {}
variable "private_rt_name1" {}
variable "private_rt_name2" {}

# SECURITY GROUP
variable "alb_sg_name" {}
variable "web_sg_name" {}
variable "db_sg_name" {}

# RDS
variable "sg_name" {}
variable "rds_username" {}
variable "rds_pwd" {
  type      = string
  sensitive = true
}
variable "db_name" {}
variable "rds_name" {}



# ALB
variable "tg_name" {}
variable "alb_name" {}

# IAM
variable "iam_role" {}
variable "iam_policy" {}
variable "instance_profile_name" {}

# AUTOSCALING
variable "ami_name" {}
variable "launch_template_name" {}
variable "asg_name" {}

# CLOUDFRONT
variable "domain_name" {}
variable "cdn_name" {}

# WAF
variable "web_acl_name" {}
