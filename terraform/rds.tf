# ── Security Group for RDS ────────────────────────────────────
resource "aws_security_group" "rds" {
  name        = "${var.project_name}-rds-sg"
  description = "Security group for RDS - only allows traffic from EKS nodes"
  vpc_id      = aws_vpc.main.id

  ingress {
    from_port       = 5432
    to_port         = 5432
    protocol        = "tcp"
    security_groups = [aws_security_group.eks_cluster.id]
    description     = "PostgreSQL access from EKS only"
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${var.project_name}-rds-sg" }
}

# ── RDS Subnet Group ──────────────────────────────────────────
resource "aws_db_subnet_group" "main" {
  name       = "${var.project_name}-db-subnet-group"
  subnet_ids = aws_subnet.database[*].id

  tags = { Name = "${var.project_name}-db-subnet-group" }
}

# ── RDS PostgreSQL Instance ───────────────────────────────────
resource "aws_db_instance" "main" {
  identifier        = "${var.project_name}-db"
  engine            = "postgres"
  engine_version    = "16.9"
  instance_class    = "db.t3.micro"   # cheapest option — fine for dev
  allocated_storage = 20
  storage_type      = "gp2"

  db_name  = var.db_name
  username = var.db_username
  password = var.db_password

  db_subnet_group_name   = aws_db_subnet_group.main.name
  vpc_security_group_ids = [aws_security_group.rds.id]

  # Security settings
  publicly_accessible     = false   # not accessible from internet
  deletion_protection     = false   # set to true in production
  skip_final_snapshot     = true    # set to false in production
  backup_retention_period = 7
  storage_encrypted       = true    # encrypt data at rest

  tags = {
    Name        = "${var.project_name}-db"
    Environment = var.environment
  }
}
