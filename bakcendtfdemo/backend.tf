terraform {
  backend "s3" {
    bucket       = "ajay-terraform-state-2026-demo"
    key          = "terraform.tfstate"
    region       = "us-east-1"
    use_lockfile = true
  }
}