terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
  backend "s3" {
    bucket = "MY-ADVANCED-DEMO-STATE" # USER SHOULD REPLACE
    key    = "devops-serverless-api/terraform.tfstate"
    region = "us-east-1"
  }
}

provider "aws" {
  region = "us-east-1"
}

module "vpc" {
  source = "./modules/vpc"
}

resource "aws_ecr_repository" "app" {
  name = "devops-serverless-api"
}

module "alb" {
  source         = "./modules/alb"
  vpc_id         = module.vpc.vpc_id
  public_subnets = module.vpc.public_subnets
}

module "ecs" {
  source           = "./modules/ecs"
  vpc_id           = module.vpc.vpc_id
  public_subnets   = module.vpc.public_subnets
  target_group_arn = module.alb.target_group_arn
  alb_sg_id        = module.alb.alb_sg_id
  ecr_repo_url     = aws_ecr_repository.app.repository_url
}

module "rds" {
  source                  = "./modules/rds"
  vpc_id                  = module.vpc.vpc_id
  private_subnets         = module.vpc.private_subnets
  allowed_security_groups = [module.ecs.ecs_sg_id]
}

output "alb_dns" {
  value = module.alb.alb_dns_name
}

output "ecr_url" {
  value = aws_ecr_repository.app.repository_url
}
