output "app_public_ip" {
  value = azurerm_public_ip.frontend.ip_address
}

output "backend_public_ip" {
  value = azurerm_public_ip.backend.ip_address
}

output "mysql_fqdn" {
  value = azurerm_mysql_flexible_server.main.fqdn
}

output "admin_user" {
  value = var.admin_username
}