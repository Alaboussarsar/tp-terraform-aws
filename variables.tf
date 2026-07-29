variable "region" {
  description = "Region AWS (AWS Academy est generalement bloque sur us-east-1)"
  type        = string
  default     = "us-east-1"
}

variable "key_name" {
  description = "Nom de la key pair EXISTANTE (creee dans la console, celle dont tu as le .pem)"
  type        = string
}

variable "my_ip" {
  description = "Ton IP publique en CIDR pour le SSH, ex: 1.2.3.4/32 (commande: curl ifconfig.me)"
  type        = string
}

variable "instance_type" {
  description = "Type d'instance (autorise en Learner Lab: t2/t3 jusqu'a large)"
  type        = string
  default     = "t3.micro"
}

variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "public_subnet_cidr" {
  type    = string
  default = "10.0.1.0/24"
}

variable "private_subnet_cidr" {
  type    = string
  default = "10.0.2.0/24"
}

variable "web_private_ip" {
  description = "IP privee fixe du serveur web (doit etre dans private_subnet_cidr)"
  type        = string
  default     = "10.0.2.10"
}
