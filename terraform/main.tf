module "network" {
  #  calling network module
  source       = "./modules/network"
  project_id   = var.project_id
  region       = var.region
  env_prefix   = var.environment
  vpc_cidr     = var.vpc_cidr
  pod_cidr     = var.pod_cidr
  service_cidr = var.service_cidr
}

module "gke" {
  # calling gke moduele 
  source       = "./modules/gke"
  project_id   = var.project_id
  region       = var.region
  env_prefix   = var.environment
  vpc_name     = module.network.vpc_name
  subnet_name  = module.network.subnet_name
  machine_type = var.machine_type
  node_count   = var.node_count
  depends_on   = [module.network]
}
