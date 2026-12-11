# VPC
vpc_name         = "2-Tier-VPC"
vpc_cidr         = "10.0.0.0/16"
igw_name         = "2-Tier-Internet-Gateway"
public_cidr1     = "10.0.1.0/24"
public_subnet1   = "2-Tier-Public-Subnet1"
public_cidr2     = "10.0.2.0/24"
public_subnet2   = "2-Tier-Public-Subnet2"
private_cidr1    = "10.0.3.0/24"
private_subnet1  = "2-Tier-Private-Subnet1"
private_cidr2    = "10.0.4.0/24"
private_subnet2  = "2-Tier-Private-Subnet2"
eip_name1        = "2-Tier-Elastic-IP1"
eip_name2        = "2-Tier-Elastic-IP2"
ngw_name1        = "2-Tier-NAT1"
ngw_name2        = "2-Tier-NAT2"
public_rt_name1  = "2-Tier-Public-Route-table1"
public_rt_name2  = "2-Tier-Public-Route-table2"
private_rt_name1 = "2-Tier-Private-Route-table1"
private_rt_name2 = "2-Tier-Private-Route-table2"

# SECURITY GROUP
alb_sg_name = "2-Tier-alb-sg"
web_sg_name = "2-Tier-web-sg"
db_sg_name  = "2-Tier-db-sg"

# RDS
sg_name      = "2-tier-rds-sg"
rds_username = "admin"
# Supply the database password securely; never commit real credentials.
rds_pwd = "REPLACE_WITH_SECURE_DATABASE_PASSWORD"
db_name      = "mydb"
rds_name     = "2-Tier-RDS"

# ALB
tg_name  = "Web-TG"
alb_name = "Web-elb"

# IAM
iam_role              = "iam_role-for-ec2-SSM"
iam_policy            = "iam_policy-for-ec2-SSM"
instance_profile_name = "iam-instance-profile-for-ec2-SSM"

# AUTOSCALING
ami_name             = "ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"
launch_template_name = "Web-template"
asg_name             = "2-Tier-ASG"


# CLOUDFRONT
# Replace with a domain name you own and control.
domain_name = "REPLACE_WITH_YOUR_OWN_DOMAIN"
cdn_name    = "2-Tier-CDN"

# WAF
web_acl_name = "2-Tier-WAF"
