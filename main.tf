provider "aws" {
  region = "us-east-1"
}

module "vpc" {
  source = "./modules/aws-vpc"

  vpc_name        = var.vpc_name
  vpc_cidr        = var.vpc_cidr
  igw_name        = var.igw_name
  public_cidr1    = var.public_cidr1
  public_subnet1  = var.public_subnet1
  public_cidr2    = var.public_cidr2
  public_subnet2  = var.public_subnet2
  private_cidr1   = var.private_cidr1
  private_subnet1 = var.private_subnet1
  private_cidr2   = var.private_cidr2
  private_subnet2 = var.private_subnet2
  eip_name1       = var.eip_name1
  eip_name2       = var.eip_name2

  ngw_name1        = var.ngw_name1
  ngw_name2        = var.ngw_name2
  public_rt_name1  = var.public_rt_name1
  public_rt_name2  = var.public_rt_name2
  private_rt_name1 = var.private_rt_name1
  private_rt_name2 = var.private_rt_name2
}

module "security-group" {
  source = "./modules/security-group"

  vpc_name    = var.vpc_name
  alb_sg_name = var.alb_sg_name
  web_sg_name = var.web_sg_name
  db_sg_name  = var.db_sg_name

  depends_on = [module.vpc]
}

module "rds" {
  source = "./modules/aws-rds"

  sg_name              = var.sg_name
  private_subnet_name1 = var.private_subnet1
  private_subnet_name2 = var.private_subnet2
  db_sg_name           = var.db_sg_name
  rds_username         = var.rds_username
  rds_pwd              = var.rds_pwd
  db_name              = var.db_name
  rds_name             = var.rds_name

  depends_on = [module.security-group]
}

module "alb" {
  source = "./modules/alb-tg"

  public_subnet_name1 = var.public_subnet1
  public_subnet_name2 = var.public_subnet2
  web_alb_sg_name     = var.alb_sg_name
  alb_name            = var.alb_name
  tg_name             = var.tg_name
  vpc_name            = var.vpc_name

  depends_on = [module.security-group]
}

module "iam" {
  source = "./modules/aws-iam"

  iam_role              = var.iam_role
  iam_policy            = var.iam_policy
  instance_profile_name = var.instance_profile_name

}

module "autoscaling" {
  source = "./modules/aws-autoscaling"

  ami_name              = var.ami_name
  launch_template_name  = var.launch_template_name
  instance_profile_name = var.instance_profile_name
  web_sg_name           = var.web_sg_name
  tg_name               = var.tg_name
  public_subnet_name1   = var.public_subnet1
  public_subnet_name2   = var.public_subnet2
  asg_name              = var.asg_name

  depends_on = [module.alb, module.iam]
}

module "route53" {
  source = "./modules/aws-waf-cdn-acm-route53"

  domain_name  = var.domain_name
  cdn_name     = var.cdn_name
  alb_name     = var.alb_name
  web_acl_name = var.web_acl_name

  depends_on = [module.alb]
}
