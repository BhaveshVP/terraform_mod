provider "aws" {
  region = "ap-south-1"
}

module "my_infra" {
  source        = "./modules"
  vpc_cidr      = "10.0.0.0/16"
  subnet_cidr   = "10.0.1.0/24"
  instance_type = "t3.micro"
  instance_name = "webapp"
  key_name      = "Terra"
  vpc_name      = "yash-vpc"
  az            = "ap-south-1a"
}
