locals {
  # Scripts que Terraform ejecuta en dw_formula_1 (solo estructura, sin datos).
  # Los datos llegan a Bronze con el pipeline de copia de Data Factory (RAW -> Bronze).
  dw_sql_scripts = [
    "1_esquemas.sql",
    "2_bronze.sql",
    "3_silver.sql",
    "4_capa_gold_parte1.sql", # modelo del docente, sin cambios
    "5_capa_gold_parte2.sql", # modelo del docente (parejas), sin cambios
    "6_gold_procedimientos.sql",
  ]

  # Los 14 CSV del dataset van completos a la capa RAW.
  csv_raw = fileset("${path.module}/../datos", "*.csv")

  tags = {
    proyecto = "dw_formula_1"
    materia  = "SIS-226"
  }
}

# 1. Grupo de recursos.
resource "azurerm_resource_group" "rg" {
  name     = "gr-ucb-formula1"
  location = var.location
  tags     = local.tags
}

# 2. Capa RAW: storage account privado, contenedor "raw" y los 14 CSV.
resource "azurerm_storage_account" "raw" {
  name                            = "stucbf1${var.sufijo}"
  resource_group_name             = azurerm_resource_group.rg.name
  location                        = azurerm_resource_group.rg.location
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  min_tls_version                 = "TLS1_2"
  allow_nested_items_to_be_public = false
  tags                            = local.tags
}

resource "azurerm_storage_container" "raw" {
  name                  = "raw"
  storage_account_name  = azurerm_storage_account.raw.name
  container_access_type = "private"
}

resource "azurerm_storage_blob" "csv" {
  for_each               = local.csv_raw
  name                   = "formula1/${each.value}"
  storage_account_name   = azurerm_storage_account.raw.name
  storage_container_name = azurerm_storage_container.raw.name
  type                   = "Block"
  source                 = "${path.module}/../datos/${each.value}"
  content_md5            = filemd5("${path.module}/../datos/${each.value}")
}

# 3. Azure SQL: servidor y base dw_formula_1 (bronze, silver y gold como esquemas).
resource "azurerm_mssql_server" "sql_server" {
  name                         = "sql-ucb-formula1-${var.sufijo}"
  resource_group_name          = azurerm_resource_group.rg.name
  location                     = azurerm_resource_group.rg.location
  version                      = "12.0"
  administrator_login          = var.sql_admin_login
  administrator_login_password = var.sql_admin_password
  minimum_tls_version          = "1.2"
  tags                         = local.tags
}

# Firewall restringido: solo la IP de mi PC puede conectarse (sqlcmd, Editor de consultas, Tableau).
resource "azurerm_mssql_firewall_rule" "mi_pc" {
  name             = "MiPC"
  server_id        = azurerm_mssql_server.sql_server.id
  start_ip_address = var.client_ip
  end_ip_address   = var.client_ip
}

# Regla especial 0.0.0.0 - 0.0.0.0: NO abre internet, solo deja entrar a servicios
# de Azure (Data Factory). Es la opcion "Permitir servicios de Azure" del portal.
resource "azurerm_mssql_firewall_rule" "servicios_azure" {
  name             = "AllowAzureServices"
  server_id        = azurerm_mssql_server.sql_server.id
  start_ip_address = "0.0.0.0"
  end_ip_address   = "0.0.0.0"
}

resource "azurerm_mssql_database" "dw" {
  name                        = "dw_formula_1"
  server_id                   = azurerm_mssql_server.sql_server.id
  collation                   = "SQL_Latin1_General_CP1_CI_AS"
  sku_name                    = "GP_S_Gen5_1"
  max_size_gb                 = 32
  min_capacity                = 0.5
  auto_pause_delay_in_minutes = 60
  tags                        = local.tags
}

# 4. Crea esquemas y tablas (bronze, silver, gold) con sqlcmd.
#    La contrasena viaja como variable de entorno (SQLCMDPASSWORD), no en la linea de comandos.
resource "terraform_data" "dw_schema" {
  triggers_replace = [
    azurerm_mssql_database.dw.id,
    [for s in local.dw_sql_scripts : filemd5("${path.module}/sql/${s}")],
  ]

  depends_on = [
    azurerm_mssql_firewall_rule.mi_pc,
    azurerm_mssql_firewall_rule.servicios_azure,
  ]

  provisioner "local-exec" {
    interpreter = ["PowerShell", "-NoProfile", "-NonInteractive", "-Command"]

    environment = {
      SQL_SERVER      = azurerm_mssql_server.sql_server.fully_qualified_domain_name
      SQL_DATABASE    = azurerm_mssql_database.dw.name
      SQL_USER        = var.sql_admin_login
      SQLCMDPASSWORD  = var.sql_admin_password
      SQL_SCRIPT_DIR  = abspath("${path.module}/sql")
      SQL_SCRIPT_LIST = join(";", local.dw_sql_scripts)
    }

    command = <<-POWERSHELL
      $ErrorActionPreference = "Stop"
      $sqlcmdCommand = Get-Command sqlcmd -ErrorAction SilentlyContinue | Select-Object -First 1
      $sqlcmd = if ($sqlcmdCommand) { $sqlcmdCommand.Source } elseif (Test-Path -LiteralPath "C:\Program Files\SqlCmd\sqlcmd.exe") { "C:\Program Files\SqlCmd\sqlcmd.exe" } else { throw "Instale sqlcmd (winget install sqlcmd) antes de ejecutar Terraform." }
      $commonArgs = @("-S", $env:SQL_SERVER, "-d", $env:SQL_DATABASE, "-U", $env:SQL_USER, "-b", "-r", "1", "-l", "60")

      $connected = $false
      for ($attempt = 1; $attempt -le 12; $attempt++) {
        & $sqlcmd @commonArgs -Q "SET NOCOUNT ON; SELECT 1;" *> $null
        if ($LASTEXITCODE -eq 0) { $connected = $true; break }
        Start-Sleep -Seconds 10
      }
      if (-not $connected) { throw "No se pudo conectar a dw_formula_1. Revisa client_ip en terraform.tfvars." }

      foreach ($scriptName in $env:SQL_SCRIPT_LIST.Split(";")) {
        $scriptPath = Join-Path $env:SQL_SCRIPT_DIR $scriptName
        Write-Host "Ejecutando $scriptName en $env:SQL_DATABASE"
        & $sqlcmd @commonArgs -i $scriptPath
        if ($LASTEXITCODE -ne 0) { throw "Fallo $scriptName (codigo $LASTEXITCODE)." }
      }
    POWERSHELL
  }
}

# 5. Data Factory: aqui se arman los pipelines y data flows (RAW -> Bronze -> Silver -> Gold).
resource "azurerm_data_factory" "adf" {
  name                = "adf-ucb-formula1-${var.sufijo}"
  resource_group_name = azurerm_resource_group.rg.name
  location            = var.adf_location
  tags                = local.tags
}
