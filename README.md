# 🏗️ 2-Tier AWS Infrastructure with Terraform

![2-Tier Architecture](https://imgur.com/X4dGBg6.gif)

## 📌 Overview

This project demonstrates a **2-Tier architecture on AWS** using **Terraform** for Infrastructure as Code (IaC). It follows a modular and security-enhanced approach to define a **scalable, secure, and maintainable** infrastructure.

### ✅ Key Features

- **Modular Architecture** – Reusable Terraform modules for better management
- **Infrastructure as Code (IaC)** – Define AWS infrastructure using Terraform
- **Security Best Practices** – IAM roles, policies, security groups, and WAF integration
- **Scalability & High Availability** – Auto Scaling, Load Balancing, and Route 53
- **Database Integration** – Managed Amazon RDS configuration
- **SSL & CDN Optimization** – Secure connections and content acceleration

---

## 📖 Step-by-Step Guide
## Prerequisites

- **Terraform** >= 1.10.0
- **AWS CLI** configured with appropriate permissions
- **An AWS account** with sufficient IAM permissions
- **A registered domain** with DNS control for the ACM, CloudFront, and Route 53 configuration
- **An AWS S3 bucket** created by the `bootstrap-s3/` configuration before initializing the main project's S3 backend

### 1️⃣ Repository

The project repository is available here:

[2-tier-iac](https://github.com/muyiwadoes/2-tier-iac)

### 2️⃣ Configure Variables

⚠️ **Important**: Before using the Terraform configuration, review `variables.tfvars`:

- Set `rds_pwd` to a secure database password. Do not commit real credentials.
- Set `domain_name` to a registered domain name you own and control. Configure its DNS before using ACM and Route 53.
- Review the remaining variable values and adjust them for your AWS environment.
- Set `bucket_name` in the `bootstrap-s3/` configuration to a globally unique S3 bucket name. Use that same bucket name to replace the placeholders in `backend.tf` and `modules/aws-iam/iam-policy.json`.

### 3️⃣ Terraform Configuration

The Terraform configuration is organized into reusable modules. The separate `bootstrap-s3/` configuration creates the shared S3 bucket first, using local Terraform state. After the bucket exists, configure the main project's S3 backend to use it. The main project stores Terraform state under `terraform-state/`, while application objects use the separate `application/` prefix. Keep the bootstrap state file secure and backed up.

The repository contains Terraform configurations for creating the shared S3 bucket and the main infrastructure. A registered domain and its Route 53 public hosted zone must already exist. The bootstrap configuration creates the S3 bucket before the main infrastructure is configured.

### 4️⃣ Infrastructure Cleanup

Infrastructure cleanup must be performed by the person who provisions the resources, using the appropriate Terraform configuration and state. Review the resources and potential data loss before authorizing any destruction.

---

## 🔧 Configuration Files

- **`main.tf`** - Main Terraform configuration with module calls
- **`variables.tf`** - Variable declarations
- **`variables.tfvars`** - Variable values and environment-specific configuration
- **`backend.tf`** - Terraform remote-state backend configuration
- **`bootstrap-s3/`** - Separate Terraform configuration for creating the shared S3 bucket before configuring the remote backend
- **`modules/`** - Reusable Terraform modules

---

## 🏗️ Project Architecture Highlights

### 🔹 **Networking & Security**

✅ **VPC & Subnets** – Segmented network environment for the application
✅ **IAM & Role-Based Access Control** – Permissions and access management
✅ **AWS WAF** – Web application firewall integration

### 🔹 **Compute & Scaling**

✅ **Auto Scaling Group** – Configurable scaling for application instances
✅ **Application Load Balancer (ALB)** – Application traffic distribution
✅ **EC2 Instances** – Compute resources for the application tier

### 🔹 **Storage & Database**

✅ **Amazon RDS** – Managed relational database configuration
✅ **S3 Buckets** – AWS storage integration where configured

### 🔹 **Networking & Optimization**

✅ **Amazon Route 53** – Domain name system integration
✅ **Amazon CloudFront (CDN)** – Content delivery network integration
✅ **SSL/TLS Encryption** – Certificate management with ACM

---

## 🛠️ Author & Community

This project is maintained by **[Muyiwa Idowu](https://github.com/muyiwadoes)**.

📧 **Connect with me:**

- **GitHub**: [@muyiwadoes](https://github.com/muyiwadoes)
- **Repository**: [2-tier-iac](https://github.com/muyiwadoes/2-tier-iac)
- **LinkedIn**: [Muyiwa Idowu](https://www.linkedin.com/in/muyiwa-idowu/)
- **Portfolio**: (https://personal-portfolio-topnuch.vercel.app/)

---

## ⭐ Support the Project

If you find this project helpful, consider **starring** ⭐ the repository and sharing it with your network!
