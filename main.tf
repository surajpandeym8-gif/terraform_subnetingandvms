variable "rg_name" {}
variable "location_name" {}

resource "azurerm_resource_group" "testsuraj" {
  name     = var.rg_name
  location = var.location_name
}

resource "azurerm_virtual_network" "vnetsp" {
  name                = "vnetsp"
  location            = azurerm_resource_group.testsuraj.location
  resource_group_name = azurerm_resource_group.testsuraj.name

  address_space = ["10.0.0.0/16"]
}

resource "azurerm_subnet" "subnetsp" {
  name                 = "subnetsp"
  resource_group_name  = azurerm_resource_group.testsuraj.name
  virtual_network_name = azurerm_virtual_network.vnetsp.name
  address_prefixes     = ["10.0.1.0/24"]
}

resource "azurerm_public_ip" "vm_pipsp" {
  name                = "vm-public-ipsp"
  location            = azurerm_resource_group.testsuraj.location
  resource_group_name = azurerm_resource_group.testsuraj.name

  allocation_method = "Static"
  sku               = "Standard"
}

resource "azurerm_network_interface" "nic" {
  name                = "vm-nicsp"
  location            = azurerm_resource_group.testsuraj.location
  resource_group_name = azurerm_resource_group.testsuraj.name

  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.subnetsp.id
    private_ip_address_allocation = "Dynamic"
    public_ip_address_id          = azurerm_public_ip.vm_pipsp.id
  }
}

resource "azurerm_network_security_group" "nsg" {
  name                = "vm-nsg"
  location            = azurerm_resource_group.testsuraj.location
  resource_group_name = azurerm_resource_group.testsuraj.name

  security_rule {
    name                       = "RDP"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "3389"
    source_address_prefix      = "*"
    destination_address_prefix = "*"
  }
}
resource "azurerm_subnet_network_security_group_association" "nsg_assoc" {
  subnet_id                 = azurerm_subnet.subnetsp.id
  network_security_group_id = azurerm_network_security_group.nsg.id
}
resource "azurerm_windows_virtual_machine" "vmsp" {
  name                = "vm-sp"
  resource_group_name = azurerm_resource_group.testsuraj.name
  location            = azurerm_resource_group.testsuraj.location
  size                = "Standard_B1ms"
  admin_username      = "usersp"
  admin_password      = "Test@1234567"

  network_interface_ids = [
    azurerm_network_interface.nic.id
  ]

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }

  source_image_reference {
    publisher = "MicrosoftWindowsServer"
    offer     = "WindowsServer"
    sku       = "2022-datacenter-azure-edition"
    version   = "latest"
  }
}

resource "azurerm_storage_account" "stg" {
  name                     = "stgdemobharadwaj01"
  resource_group_name      = azurerm_resource_group.testsuraj.name
  location                 = azurerm_resource_group.testsuraj.location
  account_tier             = "Standard"
  account_replication_type = "LRS"
}


resource "azurerm_subnet" "bastion_subnet" {
  name                 = "AzureBastionSubnet"
  resource_group_name  = azurerm_resource_group.testsuraj.name
  virtual_network_name = azurerm_virtual_network.vnetsp.name

  address_prefixes = ["10.0.2.0/26"]
}

resource "azurerm_public_ip" "bastion_pip" {
  name                = "bastion-pip"
  location            = azurerm_resource_group.testsuraj.location
  resource_group_name = azurerm_resource_group.testsuraj.name

  allocation_method = "Static"
  sku               = "Standard"
}

resource "azurerm_bastion_host" "bastionsp" {
  name                = "bastionsp"
  resource_group_name = azurerm_resource_group.testsuraj.name
  location            = azurerm_resource_group.testsuraj.location

  ip_configuration {
    name                 = "configuration"
    subnet_id            = azurerm_subnet.bastion_subnet.id
    public_ip_address_id = azurerm_public_ip.bastion_pip.id
  }
}


resource "azurerm_virtual_network" "vnetsp2" {
  name                = "vnetsp2"
  location            = azurerm_resource_group.testsuraj.location
  resource_group_name = azurerm_resource_group.testsuraj.name

  address_space = ["10.1.0.0/16"]
}

resource "azurerm_virtual_network_peering" "vnet1_to_vnet2" {
  name                      = "vnet1-to-vnet2"
  resource_group_name       = azurerm_resource_group.testsuraj.name
  virtual_network_name      = azurerm_virtual_network.vnetsp.name
  remote_virtual_network_id = azurerm_virtual_network.vnetsp.id

  allow_virtual_network_access = true
}

resource "azurerm_virtual_network_peering" "vnet2_to_vnet1" {
  name                      = "vnetsp2-to-vnetsp"
  resource_group_name       = azurerm_resource_group.testsuraj.name
  virtual_network_name      = azurerm_virtual_network.vnetsp2.name
  remote_virtual_network_id = azurerm_virtual_network.vnetsp2.id

  allow_virtual_network_access = true
}