terraform {
 required_version = ">= 1.12.0"

 required_providers {
 google = {
 source = "hashicorp/google"
 version = "~> 7.0"
 }
 }
}

module "windows_dhcp_parser" {
 source = "git::https://github.com/microsoftexpert/terraform-google-chronicle-parser.git?ref=v1.0.0"

 instance = "00000000-0000-0000-0000-000000000000"
 location = "us"
 logtype = "WINDOWS_DHCP"

 cbn = base64encode("filter { }")
 validation_skipped = true
}

output "id" {
 value = module.windows_dhcp_parser.id
}
