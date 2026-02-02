# DevOps Serverless API Implementation Plan

This project elevates the previous demo to a production-grade architecture. It introduces container orchestration, managed databases, and multi-tier networking.

## User Review Required

> [!IMPORTANT]
> **Free Tier Optimized**: This version has been refactored to use **Zero-Cost** networking. We have removed the NAT Gateway (~$32/month) and moved ECS tasks to Public Subnets.

## Proposed Changes

### 1. Infrastructure Architecture (Terraform)
We will use a modular approach for Terraform to demonstrate best practices for scale.

#### Network Layer
- **VPC**: Custom VPC with 2 Public Subnets.
- **Zero Cost**: NAT Gateway removed. ECS tasks pul images via the Internet Gateway (IGW).

#### Data Layer
- **RDS PostgreSQL**: Stays in the Private Subnets for security but uses a free-tier instance size.
- **Security Groups**: Strict rules—only the ECS service can talk to the RDS.

#### Compute Layer
- **AWS ECS (Fargate)**: Serverless container orchestration. No EC2 instances to manage!
- **Application Load Balancer (ALB)**: Distributes traffic across ECS tasks.

---

### 2. Application Development
- **App**: Node.js Express app that connects to PostgreSQL and tracks request metrics.
- **Testing**: Includes Jest for unit testing.
- **Linting**: ESLint for code quality.

---

### 3. CI/CD Pipeline (GitHub Actions)
- **Quality Gate**: Runs tests and linting before any deployment.
- **Infrastructure**: Automated Terraform plan/apply with OIDC.
- **Zero-Downtime Deployment**: Uses the `aws-actions/amazon-ecs-deploy-task-definition` action to perform rolling updates.

## Verification Plan

### Automated Tests
- `npm test` (Unit tests)
- `terraform validate`
- `terraform fmt -check`

### Manual Verification
1. Deploy infrastructure via CI/CD.
2. Verify the ALB DNS name provides the application front end.
3. Check that the application correctly reads/writes to the RDS database.
