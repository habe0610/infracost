provider "aws" {
  region = "us-east-1"
}


data "aws_vpc" "default" {
  default = true
}


data "aws_subnets" "default_subnets" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

resource "aws_security_group" "rds_sg" {
  name        = "infracost-rds-sg"
  description = "Security group for RDS test"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    from_port   = 3306
    to_port     = 3306
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "infracost-rds-sg"
  }
}

resource "aws_db_subnet_group" "rds_subnet_group" {
  name       = "infracost-rds-subnet-group"
  subnet_ids = data.aws_subnets.default_subnets.ids

  tags = {
    Name = "infracost-rds-subnet-group"
  }
}

resource "aws_db_parameter_group" "rds_param_group" {
  name   = "infracost-rds-params"
  family = "mysql5.7"

  parameter {
    name  = "slow_query_log"
    value = "1"
  }

  tags = {
    Name = "infracost-rds-parameter-group"
  }
}


resource "aws_db_instance" "infracost_rds_test" {
  identifier             = "infracost-rds-test-db"

  engine                 = "mysql"
  engine_version         = "5.7.44"   
  instance_class         = "db.t3.large"

  allocated_storage      = 20
  storage_type           = "gp2"

  username               = "admin"
  password               = "mysql"

  db_subnet_group_name   = aws_db_subnet_group.rds_subnet_group.name
  vpc_security_group_ids = [aws_security_group.rds_sg.id]

  publicly_accessible    = false
  skip_final_snapshot    = true

  backup_retention_period = 7
  monitoring_interval     = 60

  tags = {
    Name        = "infracost-rds"
    Environment = "dev"
    Project     = "infracost-test1"
  }
}