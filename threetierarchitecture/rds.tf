
# Generate Database Password

resource "random_password" "db_password" {
  length           = 20
  special          = false
  override_special = ""
}

# DB Subnet Group

resource "aws_db_subnet_group" "db_subnet" {
  name = "three-tier-db-subnet-group"

  subnet_ids = [
    aws_subnet.db1.id,
    aws_subnet.db2.id
  ]

  tags = {
    Name = "three-tier-db-subnet-group"
  }
}

# Primary RDS MySQL

resource "aws_db_instance" "primary" {
  identifier = "three-tier-mysql-primary"

  engine         = "mysql"
  instance_class = "db.t3.micro"

  allocated_storage = 20
  storage_type      = "gp3"

  db_name  = "appdb"
  username = "admin"
  password = random_password.db_password.result

  port = 3306

  db_subnet_group_name = aws_db_subnet_group.db_subnet.name

  vpc_security_group_ids = [
    aws_security_group.rds_sg.id
  ]

  publicly_accessible = false

  multi_az = false

  storage_encrypted = true

  backup_retention_period = 1

  auto_minor_version_upgrade = true

  deletion_protection = false

  skip_final_snapshot = true

  apply_immediately = true

  tags = {
    Name = "three-tier-primary-db"
  }
}

# RDS Read Replica

resource "aws_db_instance" "replica" {
  identifier = "three-tier-mysql-replica"

  replicate_source_db = aws_db_instance.primary.identifier

  instance_class = "db.t3.micro"

  db_subnet_group_name = aws_db_subnet_group.db_subnet.name

  vpc_security_group_ids = [
    aws_security_group.rds_sg.id
  ]

  publicly_accessible = false

  availability_zone = data.aws_availability_zones.available.names[1]

  auto_minor_version_upgrade = true

  deletion_protection = false

  skip_final_snapshot = true

  apply_immediately = true

  tags = {
    Name = "three-tier-read-replica"
  }
}
