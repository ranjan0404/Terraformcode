variable "VM"{}

data "azurerm_network_interface" "NIC" {
    for_each = var.VM
  name                = each.value.nic_name
  resource_group_name = each.value.resource_group_name
}

resource "azurerm_linux_virtual_machine" "VM" {
    for_each = var.VM
  name                = each.value.name
  location            = each.value.location
  resource_group_name = each.value.resource_group_name
  admin_username = each.value.admin_username
  admin_password = each.value.admin_password
  size = each.value.size
disable_password_authentication = each.value.disable_password_authentication
network_interface_ids = [ data.azurerm_network_interface.NIC[each.key].id ,]

    os_disk {
    caching              = each.value.caching
    storage_account_type = each.value.storage_account_type
  }

  source_image_reference {
    publisher = "Canonical"
    offer     = "UbuntuServer"
    sku       = "16.04-LTS"
    version   = "latest"
  }

  }