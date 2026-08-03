module "resource_group" {
  source   = "../Child/Resource"
  Resource = var.Resources
}

module "storage_account" {
  depends_on = [module.resource_group]
  source     = "../Child/Storageaccount"
  Storage    = var.Storages

}

module "Virtual_network" {
  depends_on = [module.resource_group]
  source     = "../Child/Virtualnetwork"
  VNET       = var.VNETS
}

module "Subnet" {
  depends_on = [module.Virtual_network]
  source     = "../Child/Subnet"
  Subnet     = var.Subnets
}
module "PIP" {
  depends_on = [module.resource_group]
  source     = "../Child/PIP"
  PIP        = var.PIPS
}
module "NIC" {
  depends_on = [module.Subnet, module.PIP]
  source     = "../Child/NIC"
  NIC        = var.NICS
}
module "VM" {
  depends_on = [module.NIC]
  source     = "../Child/VirtualMachine"
  VM         = var.VMS
}