variable "location" {
  description = "Azure region"
}

variable "admin_username" {
  description = "Admin username for the VMs"
}

variable "ssh_public_key_path" {
  description = "Path to your SSH public key"
}

variable "mysql_admin_username" {
  description = "Admin username for MySQL Flexible Server"
}

variable "mysql_admin_password" {
  description = "Admin password for MySQL Flexible Server"
  sensitive   = true
}

variable "db_name" {
  description = "Name of the MySQL database"
  default     = "epicbook"
}