terraform {
  backend "s3" {
    bucket = "statebuvket"
    key = "terraform.tfstate"
    use_lockfile = true
    region= "us-east-1"    
  }
}