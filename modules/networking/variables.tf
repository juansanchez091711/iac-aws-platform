# modules/networking/variables.tf

variable "name" {
  description = "Prefijo para nombrar todos los recursos de red"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.name))
    error_message = "El nombre solo puede contener letras minúsculas, números y guiones."
  }
}

variable "vpc_cidr" {
  description = "CIDR block para la VPC. Debe ser /16 para permitir suficientes subnets"
  type        = string

  validation {
    condition     = can(cidrhost(var.vpc_cidr, 0))
    error_message = "El CIDR de la VPC no es válido."
  }
}

variable "azs" {
  description = "Lista de Availability Zones a usar"
  type        = list(string)
  default     = []
}

variable "private_subnets" {
  description = "Lista de CIDRs para subnets privadas (una por AZ)"
  type        = list(string)
  default     = []
}

variable "public_subnets" {
  description = "Lista de CIDRs para subnets públicas (una por AZ)"
  type        = list(string)
  default     = []
}

variable "intra_subnets" {
  description = "Subnets sin acceso a internet, para EKS control plane"
  type        = list(string)
  default     = []
}

variable "enable_nat_gateway" {
  description = "Crear NAT Gateway para subnets privadas"
  type        = bool
  default     = true
}

variable "single_nat_gateway" {
  description = "Usar un solo NAT Gateway (menor costo, menor HA). Solo para non-prod"
  type        = bool
  default     = false
}

variable "enable_dns_hostnames" {
  description = "Habilitar DNS hostnames en la VPC"
  type        = bool
  default     = true
}

variable "enable_vpn_gateway" {
  description = "Crear VPN Gateway"
  type        = bool
  default     = false
}
