# DevOps Serverless API Walkthrough

This project demonstrates a production-grade AWS architecture using **ECS Fargate**, **RDS PostgreSQL**, and a **Multi-tier Network (VPC)**.

## Architecture Highlights (Free Tier Optimized)
- **Zero Cost Networking**: Removed the NAT Gateway (~$32/month cost). ECS services now pull images via the **Internet Gateway** from Public Subnets.
- **VPC & Networking**: Custom VPC with public subnets for the Load Balancer and ECS Tasks. RDS remains in private subnets for security.
- **Compute Layer**: Serverless ECS Fargate cluster. No servers to maintain!
- **Automation**: Unified CI/CD pipeline with linting, unit tests, automated infra provisioning, and blue/green-style rolling deployments.

## Setup Instructions

### 1. One-Time Bootstrap
1. **S3 Backend**: Create an S3 bucket for Terraform state and update `bucket` in `terraform/main.tf`.
2. **OIDC & IAM**: Run `terraform apply` locally Once from the `terraform/` folder to create the OIDC Provider and IAM Role.
    - Set `github_repo` variable to your repo path (e.g., `username/devops-serverless-api`).
3. **ECR Repository**: This will be created by Terraform in the first run.

### 2. GitHub Secrets
Configure these in your GitHub repository:
- `AWS_ACCOUNT_ID`: Your 12-digit AWS Account ID.

### 3. The CI/CD Pipeline ([pipeline.yml](file:///.github/workflows/pipeline.yml))
The pipeline follows these stages:
1. **Test & Lint**: Fast fail if code quality or unit tests don't pass.
2. **Infrastructure**: Automatically provisions or updates your AWS environment.
3. **Build & Deploy**:
    - Builds the production Docker image.
    - Pushes to ECR.
    - Performs a rolling update to ECS Fargate.

## Verification
1. Push code to `main`.
2. Monitor the "Actions" tab in GitHub.
3. Once finished, find the `alb_dns` in the Terraform output.
4. Visit `http://<ALB_DNS>` to see your app live, showing the database timestamp!

---

## Technical Details
## Architecture Visualized

```mermaid
graph TD
    User([User/Student])
    subgraph GitHub
        Code["Source Code (app + terraform)"]
        GHA["GitHub Actions Pipeline"]
    end
    
    subgraph AWS_Cloud ["AWS Cloud (Free Tier)"]
        subgraph VPC ["Custom VPC"]
            IGW["Internet Gateway"]
            ALB["Application Load Balancer (Public Subnets)"]
            
            subgraph ECS_Pool ["ECS Fargate (Public Subnets)"]
                Task1["Container Task 1"]
                Task2["Container Task 2"]
            end
            
            subgraph Data_Layer ["Data Layer (Private Subnets)"]
                RDS[("RDS PostgreSQL")]
            end
        end
        
        ECR["Amazon ECR (Image Registry)"]
    end

    User -->|Push/PR| Code
    Code -->|Trigger| GHA
    GHA -->|Provision| VPC
    GHA -->|Push Image| ECR
    GHA -->|Deploy| ECS_Pool
    
    User -->|Access APP| ALB
    ALB -->|Forward| Task1
    ALB -->|Forward| Task2
    Task1 -->|Connect| RDS
    Task2 -->|Connect| RDS
    ECS_Pool -.->|Pull Image| IGW
    IGW -.->|Access| ECR
```
