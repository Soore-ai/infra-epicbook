variable "location" {
  description = "Azure region"
}

variable "admin_username" {
  description = "Admin username for the VMs"
}

variable "ssh_public_key_path" {
  description = "Path to your SSH public key"
}

variable "db_name" {
  description = "Name of the MySQL database"
  default     = "bookstore"
}