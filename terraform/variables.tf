# Los valores reales van en terraform.tfvars, que NO se sube a GitHub (.gitignore).
# Copia terraform.tfvars.example como terraform.tfvars y completa tus datos.

variable "sufijo" {
  description = "Sufijo corto en minusculas para que los nombres sean unicos en Azure (ej: ale2026)"
  type        = string
}

variable "location" {
  description = "Region del grupo de recursos, storage y Azure SQL"
  type        = string
  default     = "brazilsouth"
}

variable "adf_location" {
  description = "Region de Data Factory (en Azure for Students brazilsouth no siempre lo permite)"
  type        = string
  default     = "eastus"
}

variable "sql_admin_login" {
  description = "Usuario administrador del servidor Azure SQL"
  type        = string
}

variable "sql_admin_password" {
  description = "Contrasena del administrador SQL (min. 8 caracteres con mayusculas, minusculas, numeros y simbolo)"
  type        = string
  sensitive   = true
}

variable "client_ip" {
  description = "Tu IP publica, la unica PC que puede conectarse a Azure SQL (ver https://ifconfig.me)"
  type        = string
}
