terraform {
  backend "s3" {
    bucket = "terraform-state-748999352906-dev"
    key = "dev/terraform.tfstate"
    region = "eu-central-1"
  }
}
