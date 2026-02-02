variable "vpc_id" {}
variable "private_subnets" {}
variable "allowed_security_groups" {
  type = list(string)
}

resource "aws_db_subnet_group" "rds" {
  name       = "devops-serverless-rds-subnet-group"
  subnet_ids = var.private_subnets
}

resource "aws_security_group" "rds" {
  name   = "devops-serverless-rds-sg"
  vpc_id = var.vpc_id

  ingress {
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = var.allowed_security_groups
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "aws_db_instance" "postgres" {
  identifier           = "devops-serverless-db"
  engine               = "postgres"
  engine_version       = "15.4"
  instance_class       = "db.t4g.micro"
  allocated_storage    = 20
  db_name              = "devopsdemo"
  username             = "postgres"
  password             = "Password123!" # In real world, use a secret manager
  db_subnet_group_name = aws_db_subnet_group.rds.name
  vpc_security_group_ids = [aws_security_group.rds.id]
  skip_final_snapshot  = true
}

output "db_endpoint" {
  value = aws_db_instance.postgres.endpoint
}
