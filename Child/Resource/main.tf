variable "Resource"{}
resource "azurerm_resource_group" "RG_group" {
    for_each = var.Resource
    name = each.value.name
  location = each.value.location
}