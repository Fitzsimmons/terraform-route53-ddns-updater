variable "aws_access_key" {}
variable "aws_secret_key" {}
variable "domain_name" {}
variable "zone_id" {}
variable "ipv6" {
  type    = bool
  default = false
}

terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region     = "us-east-1"
  access_key = var.aws_access_key
  secret_key = var.aws_secret_key
}

data "http" "external_ipv4_address" {
  url = "https://ipv4.icanhazip.com"
}

moved {
  from = aws_route53_record.root
  to   = aws_route53_record.root_ipv4
}

resource "aws_route53_record" "root_ipv4" {
  zone_id = var.zone_id
  name    = var.domain_name
  type    = "A"
  ttl     = "1"
  records = ["${trimspace(data.http.external_ipv4_address.response_body)}"]
}

data "http" "external_ip_address" {
  url = "https://ipv4.icanhazip.com"
}

data "http" "external_ipv6_address" {
  count = var.ipv6 ? 1 : 0
  url   = "https://ipv6.icanhazip.com"
}

resource "aws_route53_record" "root_ipv6" {
  count   = var.ipv6 ? 1 : 0
  zone_id = var.zone_id
  name    = var.domain_name
  type    = "AAAA"
  ttl     = "1"
  records = ["${trimspace(data.http.external_ipv6_address[0].response_body)}"]
}
