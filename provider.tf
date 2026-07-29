terraform {
  required_version = ">= 1.3"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.region

  # AWS Academy: les identifiants (avec aws_session_token) sont lus depuis
  # ~/.aws/credentials ou les variables d'environnement. Ils changent a chaque
  # demarrage du lab : il faut les recopier depuis "AWS Details" -> "AWS CLI".

  default_tags {
    tags = {
      Project = "TP-ReverseProxy"
    }
  }
}
