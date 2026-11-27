resource "azurerm_resource_group" "rg" {
  name     = "dev-rg"
  location = "central india"
}

resource "azurerm_virtual_network" "devvnet" {
  name                = "dev-vn"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  address_space       = ["10.0.0.0/16"]
}

resource "azurerm_subnet" "devsubnet" {
  name                 = "example-sn"
  resource_group_name  = azurerm_resource_group.rg.name
  virtual_network_name = azurerm_virtual_network.devvnet.name
  address_prefixes     = ["10.0.2.0/24"]
 
}


resource "azurerm_postgresql_flexible_server" "example" {
  name                          = "nextops-dev-pg-271126"
  resource_group_name           = azurerm_resource_group.rg.name
  location                      = "Canada Central"
  version                       = "18"
  public_network_access_enabled = true
  administrator_login           = "admin12"
  administrator_password        = var.db_password
  zone                          = "1"

  storage_mb   = 32768
  storage_tier = "P4"

  sku_name   = "B_Standard_B1ms"
  geo_redundant_backup_enabled = false
  auto_grow_enabled            = false
 

}
resource "azurerm_postgresql_flexible_server_firewall_rule" "example" {
  name             = "AllowMyLaptop"
  server_id        = azurerm_postgresql_flexible_server.example.id
  start_ip_address = var.my_public_ip
  end_ip_address   = var.my_public_ip
}

resource "azurerm_postgresql_flexible_server_database" "db" {
  name      = "nextops"
  server_id = azurerm_postgresql_flexible_server.example.id
  charset   = "UTF8"
  collation = "en_US.utf8"
}

resource "azurerm_service_plan" "devplan" {
  name                = "dev-appservice-plan"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location

  os_type  = "Linux"
  sku_name = "B1"
}
resource "azurerm_linux_web_app" "frontend" {
  name                = "nextops-frontend-dev-2026"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  service_plan_id     = azurerm_service_plan.devplan.id

  https_only = true

  site_config {
    always_on = true

    application_stack {
      node_version = "20-lts"
    }
  }

  app_settings = {
    SCM_DO_BUILD_DURING_DEPLOYMENT = "true"
  }
}
resource "azurerm_linux_web_app" "backend" {
  name                = "nextops-backend-dev-2026"
  resource_group_name = azurerm_resource_group.rg.name
  location            = azurerm_resource_group.rg.location
  service_plan_id     = azurerm_service_plan.devplan.id

  https_only = true

  site_config {
    always_on = true

    application_stack {
      python_version = "3.12"
    }
  }

  app_settings = {
    SCM_DO_BUILD_DURING_DEPLOYMENT = "true"
  }
}