locals {
  base_name = "sandbox-${var.environment}"

  common_labels = merge(
    var.labels,
    {
      environment = var.environment
      created-by  = "terraform"
    }
  )

  # Convert count to a map for for_each
  sandboxes = {
    for i in range(var.sandbox_count) :
    "sandbox-${i + 1}" => {
      index          = i + 1
      vpc_cidr_block = "10.${i + 1}.0.0/16"
    }
  }
}

resource "random_string" "suffix" {
  for_each = local.sandboxes
  length   = 6
  special  = false
  upper    = false
}

module "sandbox" {
  source   = "./modules/sandbox"
  for_each = local.sandboxes

  project_id     = var.project_id
  region         = var.region
  sandbox_name   = "${local.base_name}-${each.value.index}-${random_string.suffix[each.key].result}"
  sandbox_number = each.value.index

  vpc_cidr_block = each.value.vpc_cidr_block

  enable_external_ip = var.enable_external_ip
  machine_type       = var.machine_type
  boot_disk_size     = var.boot_disk_size

  labels = merge(
    local.common_labels,
    {
      sandbox-id     = each.value.index
      sandbox-suffix = random_string.suffix[each.key].result
    }
  )
}