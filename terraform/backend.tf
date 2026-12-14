terraform {
  backend "s3" {
    bucket       = "onpk-tfstate-bucket"
    key          = "onpk/terraform.tfstate"
    region       = "eu-north-1"
    encrypt      = true
    use_lockfile = true
  }
}