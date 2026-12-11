# 🏗️ 2-Tier AWS Infrastructure with Terraform

![2-Tier Architecture](images/2-tier-architecture.gif)

## 📌 Overview

This project demonstrates a modular **2-Tier AWS architecture** provisioned using **Terraform** for Infrastructure as Code (IaC).

The architecture separates the application tier from the database tier. The application tier uses Amazon EC2 instances managed by an Auto Scaling Group (ASG), with incoming traffic distributed through an Application Load Balancer (ALB).

Amazon CloudFront provides content delivery and HTTPS access for viewers, while AWS Web Application Firewall (WAF) provides an additional security layer.

The database tier uses Amazon Aurora MySQL in private subnets. The infrastructure is organized into reusable Terraform modules to improve maintainability and simplify management.

A shared Amazon S3 bucket supports remote Terraform state storage and application object storage through separate prefixes and access permissions.

### ✅ Key Features

- **Modular Architecture** – Reusable Terraform modules for networking, compute, database, IAM and edge services.
- **Infrastructure as Code** – AWS infrastructure defined through Terraform.
- **Network Segmentation** – Public and private subnets distributed across two Availability Zones.
- **High Availability** – Multiple NAT Gateways, an Application Load Balancer and Auto Scaling.
- **Database Integration** – Amazon Aurora MySQL cluster with a primary instance and a read replica.
- **Security Best Practices** – IAM roles and policies, security groups, encrypted database storage and AWS WAF.
- **Content Delivery** – CloudFront distribution with ACM-managed TLS certificates.
- **Remote Terraform State** – Versioned and encrypted S3 storage with native S3 state locking.
- **Application Object Storage** – Application objects separated from Terraform state through dedicated S3 prefixes.
- **Instance Management** – EC2 IAM instance profile and Systems Manager permissions.
- **Metadata Protection** – EC2 launch template requires IMDSv2.

---

## 📁 Project Directory Structure

The repository contains a root Terraform configuration, a separate S3 bootstrap configuration and reusable infrastructure modules.

![2-Tier Project Directory Structure](images/project-structure.png)

```text
2-tier-iac/
├── README.md
├── backend.tf
├── main.tf
├── variables.tf
├── variables.tfvars
├── bootstrap-s3/
│   ├── main.tf
│   ├── outputs.tf
│   └── variables.tf
├── images/
│   └── project-structure.png
└── modules/
    ├── alb-tg/
    │   ├── gather.tf
    │   ├── main.tf
    │   └── variables.tf
    ├── aws-autoscaling/
    │   ├── deploy.sh
    │   ├── gather.tf
    │   ├── main.tf
    │   └── variable.tf
    ├── aws-iam/
    │   ├── iam-instance-profile.tf
    │   ├── iam-policy.json
    │   ├── iam-policy.tf
    │   ├── iam-role.json
    │   ├── iam-role.tf
    │   └── variables.tf
    ├── aws-rds/
    │   ├── gather.tf
    │   ├── main.tf
    │   └── variables.tf
    ├── aws-vpc/
    │   ├── main.tf
    │   └── variables.tf
    ├── aws-waf-cdn-acm-route53/
    │   ├── acm.tf
    │   ├── cdn.tf
    │   ├── gather.tf
    │   ├── route53.tf
    │   ├── variables.tf
    │   └── waf.tf
    └── security-group/
        ├── gather.tf
        ├── main.tf
        └── variable.tf
```

---

## 🧩 Terraform Modules

The root Terraform configuration calls the reusable modules under `modules/`. Each module manages a specific infrastructure component.

### 1. VPC — `modules/aws-vpc/`

Creates the network foundation:

- One VPC with DNS support and DNS hostnames enabled.
- Two public subnets across separate Availability Zones.
- Two private subnets across separate Availability Zones.
- An Internet Gateway for public subnet connectivity.
- Two NAT Gateways with Elastic IP addresses.
- Public and private route tables.

Each private subnet uses a NAT Gateway in its corresponding Availability Zone for outbound internet connectivity. Private resources are not assigned direct public internet routes.

### 2. Security Groups — `modules/security-group/`

Defines traffic controls between the infrastructure tiers:

- **ALB security group:** Permits HTTP traffic from the AWS-managed CloudFront origin-facing prefix list.
- **Web-tier security group:** Permits application traffic from the ALB security group.
- **Database security group:** Permits MySQL traffic on port 3306 only from the web-tier security group.

The ALB listener and target group use HTTP on port 80. The web-tier security group also retains its configured port 443 ingress rule from the ALB security group.

### 3. Application Load Balancer — `modules/alb-tg/`

Creates:

- An Application Load Balancer.
- A target group for the application instances.
- An HTTP listener on port 80.

The target group distributes application traffic to registered EC2 instances and supports load balancer health checks.

### 4. Auto Scaling — `modules/aws-autoscaling/`

Creates the EC2 launch template and Auto Scaling Group.

The configuration includes:

- Ubuntu-based EC2 instances.
- An IAM instance profile.
- IMDSv2 enforcement.
- EC2 placement across the configured public subnets.
- Load balancer health checks.
- CPU-based scaling policies.
- A deployment script that installs Nginx and retrieves a sample website template.

The Auto Scaling Group is configured with a minimum capacity of two instances and a maximum capacity of four instances.

The deployment script downloads the sample website from Tooplate. This is third-party content and remains subject to its own terms and licensing conditions.

### 5. IAM — `modules/aws-iam/`

Creates the EC2 IAM role, IAM policy and instance profile.

The permissions support:

- AWS Systems Manager access.
- Communication with the required Systems Manager services.
- Listing the shared S3 bucket under the permitted application prefix.
- Reading and writing application objects under `application/`.

Application object permissions are restricted to the `application/` prefix. The EC2 role is not granted access to the Terraform state prefix.

### 6. RDS — `modules/aws-rds/`

Creates an Amazon Aurora MySQL database configuration:

- An Aurora MySQL cluster.
- A primary database instance.
- A read replica.
- A database subnet group using private subnets.
- Encrypted database storage.
- Security group access restricted to the web tier.
- Seven-day backup retention.

The cluster uses the configured Aurora MySQL engine version and database instance settings.

**Important:** The current configuration sets `skip_final_snapshot = true`. Destroying the database cluster can therefore result in permanent data loss if a separate backup has not been retained.

### 7. CloudFront, ACM, Route 53 and WAF — `modules/aws-waf-cdn-acm-route53/`

Configures the domain and edge services:

- An ACM certificate covering the apex domain and its `www` subdomain.
- DNS validation records.
- Route 53 records for the domain.
- A CloudFront distribution.
- HTTPS redirection for viewer connections.
- AWS WAF with an AWS-managed Anonymous IP List rule group.

The CloudFront distribution uses HTTPS between viewers and CloudFront. Its configured connection to the ALB origin uses HTTP on port 80. This is not end-to-end HTTPS encryption between CloudFront and the ALB.

An existing Route 53 public hosted zone is required. The module configures records within that zone; it does not create the hosted zone.

---

## 📖 Step-by-Step Guide

### Prerequisites

Before using the Terraform configuration, ensure you have:

- **Terraform:** Version 1.10.0 or later.
- **AWS CLI:** Installed and configured with appropriate credentials.
- **AWS Account:** Permissions to create and manage the required AWS resources.
- **Registered Domain:** A domain name that you own and control.
- **Route 53 Hosted Zone:** An existing public hosted zone for the domain.
- **S3 Bucket Name:** A globally unique name for the shared bucket.
- **Git:** Installed to clone the repository.

The main Terraform configuration uses the `us-east-1` AWS region. CloudFront-scoped ACM certificates and WAF resources require the appropriate US East (N. Virginia) regional configuration.

### 1. Clone the Repository

```bash
git clone https://github.com/muyiwadoes/2-tier-iac.git
cd 2-tier-iac
```

### 2. Configure AWS Credentials

Configure AWS credentials securely using your preferred AWS authentication method.

Do not place AWS access keys, secret keys or other credentials directly in Terraform source files or commit them to the repository.

You can verify the active AWS identity with:

```bash
aws sts get-caller-identity
```

### 3. Configure Terraform Variables

Review `variables.tfvars` before initializing the main infrastructure configuration.

Update the placeholders and environment-specific values:

- `rds_pwd` – Replace with a strong database password.
- `domain_name` – Replace with a registered domain name you own and control.
- Other variables – Review subnet, instance, database and infrastructure values and adjust them for your environment.

Do not commit real database passwords or other secrets.

The domain must have an existing Route 53 public hosted zone. Ensure the domain's nameserver delegation points to that hosted zone before relying on DNS validation and domain records.

### 4. Create the Shared S3 Bucket

The repository contains a separate Terraform configuration under `bootstrap-s3/`. It creates the shared S3 bucket before the main Terraform configuration initializes its remote backend.

The bootstrap configuration uses local Terraform state. Keep that state file secure and backed up.

Move into the bootstrap directory:

```bash
cd bootstrap-s3
```

Initialize the bootstrap configuration:

```bash
terraform init
```

Create a globally unique S3 bucket name and review the proposed resources:

```bash
terraform plan -var="bucket_name=YOUR_GLOBALLY_UNIQUE_BUCKET_NAME"
```

After reviewing the plan, create the bucket:

```bash
terraform apply -var="bucket_name=YOUR_GLOBALLY_UNIQUE_BUCKET_NAME"
```

The bucket configuration enables versioning, server-side encryption and public access blocking.

### 5. Configure the Main S3 Backend

Return to the project root:

```bash
cd ..
```

Replace the S3 bucket placeholder with the same bucket name used by the bootstrap configuration in both:

- `backend.tf`
- `modules/aws-iam/iam-policy.json`

The main Terraform backend stores its state under:

```text
terraform-state/2-tier-iac.tfstate
```

Application objects use a separate prefix:

```text
application/
```

This separation allows the application IAM policy to access application objects without granting access to the Terraform state prefix.

The main S3 backend must reference an existing bucket. Do not initialize the main configuration before creating the bucket and configuring the backend.

### 6. Initialize and Validate the Main Configuration

From the project root, initialize Terraform:

```bash
terraform init
```

Format the Terraform configuration:

```bash
terraform fmt -recursive
```

Validate the configuration:

```bash
terraform validate
```

### 7. Review and Apply the Infrastructure

Generate an execution plan using the variable file:

```bash
terraform plan -var-file=variables.tfvars
```

Review the proposed changes carefully, including:

- Resource costs.
- Network exposure.
- IAM permissions.
- Database configuration and backup requirements.
- Domain and certificate configuration.
- S3 backend and bucket settings.

After reviewing the plan and confirming the configuration is appropriate for your environment, apply it:

```bash
terraform apply -var-file=variables.tfvars
```

Terraform requests confirmation before creating the infrastructure.

### 8. Verify the Infrastructure

After deployment, review the resources and outputs in your AWS account.

Check that:

- The CloudFront distribution is deployed and associated with the expected domain.
- The ACM certificate is issued and covers the configured domain names.
- Route 53 records resolve to the intended CloudFront distribution.
- The ALB has healthy registered targets.
- The Auto Scaling Group has the expected EC2 capacity.
- The application is reachable through the configured domain.
- The Aurora cluster and its instances are available in the intended private subnets.

These checks must be performed by the person deploying the project. The presence of Terraform configurations in this repository does not imply that the infrastructure has already been deployed or verified.

---

## 🧹 Infrastructure Cleanup

When the infrastructure is no longer required, use the same Terraform configuration and state that were used to create it.

From the project root, review the destruction plan:

```bash
terraform plan -destroy -var-file=variables.tfvars
```

Review the resources and potential data loss before proceeding.

If the destruction plan is understood and approved:

```bash
terraform destroy -var-file=variables.tfvars
```

### Important Cleanup Considerations

- The shared S3 bucket is created separately by `bootstrap-s3/`. Destroying the main infrastructure does not automatically remove that bucket.
- The Aurora configuration uses `skip_final_snapshot = true`. Database destruction can permanently delete database data.
- The shared S3 bucket has versioning enabled. Before deleting it, account for all object versions and delete markers, including Terraform state and application objects.
- Preserve any Terraform state or application data that must be retained.
- Keep the bootstrap state file secure until the bucket cleanup is complete and the state is no longer needed.

Do not delete the shared state bucket while its Terraform state is still required.

---

## 🔧 Configuration Files

| File or Directory | Description |
|---|---|
| `main.tf` | Root Terraform configuration and module calls. |
| `variables.tf` | Root variable declarations. |
| `variables.tfvars` | Example variable values for environment configuration. |
| `backend.tf` | Main Terraform S3 remote-state backend configuration. |
| `bootstrap-s3/` | Separate Terraform configuration for creating the shared S3 bucket. |
| `modules/` | Reusable infrastructure modules. |
| `images/` | Project architecture and directory structure images. |

---

## 🏗️ Project Architecture Highlights

### 🔹 Networking & Security

- **Amazon VPC** – Isolated network environment.
- **Public and Private Subnets** – Network segmentation across two Availability Zones.
- **Internet Gateway and NAT Gateways** – Internet connectivity for the appropriate subnet tiers.
- **Security Groups** – Controlled traffic between CloudFront, ALB, web instances and the database.
- **IAM** – Role-based permissions for EC2 and application access.
- **AWS WAF** – Web application firewall integration.

### 🔹 Compute & Scaling

- **Amazon EC2** – Compute instances for the application tier.
- **Auto Scaling Group** – Configurable instance capacity and CPU-based scaling.
- **Application Load Balancer** – Application traffic distribution and health checks.

### 🔹 Storage & Database

- **Amazon Aurora MySQL** – Managed relational database cluster with a primary instance and read replica.
- **Amazon S3** – Shared storage for Terraform state and application objects, separated by prefixes.

### 🔹 Content Delivery & DNS

- **Amazon CloudFront** – Content delivery and HTTPS viewer access.
- **Amazon Route 53** – Domain name system integration using an existing public hosted zone.
- **AWS Certificate Manager** – TLS certificate provisioning and DNS validation.

---

## 🛠️ Author & Community

This project is maintained by **[Muyiwa Idowu](https://github.com/muyiwadoes)**.

Connect with me:

- **GitHub:** [@muyiwadoes](https://github.com/muyiwadoes)
- **Repository:** [2-tier-iac](https://github.com/muyiwadoes/2-tier-iac)
- **LinkedIn:** [Muyiwa Idowu](https://www.linkedin.com/in/muyiwa-idowu/)
- **Portfolio:** [Topnuch](https://personal-portfolio-topnuch.vercel.app/)

---

## ⭐ Support the Project

If you find this project helpful, consider starring the repository and sharing it with your network.
