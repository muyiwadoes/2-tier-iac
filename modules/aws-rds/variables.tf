variable "sg_name" {}
variable "private_subnet_name1" {}
variable "private_subnet_name2" {}
variable "db_sg_name" {}
variable "rds_username" {}
variable "rds_pwd" {
  type      = string
  sensitive = true
}
variable "db_name" {}
variable "rds_name" {}