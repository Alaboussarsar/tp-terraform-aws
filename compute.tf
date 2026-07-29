# --- Bastion Host (sous-reseau public, IP publique auto, point d'entree SSH) ---
resource "aws_instance" "bastion" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.bastion.id]
  key_name               = var.key_name
  tags                   = { Name = "tp-bastion" }
}

# --- Serveur Web (sous-reseau prive, aucune IP publique, IP fixe) ---
resource "aws_instance" "web" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.private.id
  private_ip             = var.web_private_ip
  vpc_security_group_ids = [aws_security_group.web.id]
  key_name               = var.key_name
  user_data              = file("${path.module}/templates/web_user_data.sh")

  depends_on = [aws_nat_gateway.nat, aws_route_table_association.private]

  tags = { Name = "tp-web-server" }
}

# --- Reverse Proxy (sous-reseau public) ---
resource "aws_instance" "rp" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.rp.id]
  key_name               = var.key_name

  user_data = templatefile("${path.module}/templates/rp_user_data.sh.tftpl", {
    web_ip = var.web_private_ip
  })

  tags = { Name = "tp-reverse-proxy" }
}

# --- IP publique STABLE pour le RP (survit au stop/start du lab) ---
resource "aws_eip" "rp" {
  domain     = "vpc"
  instance   = aws_instance.rp.id
  tags       = { Name = "tp-rp-eip" }
  depends_on = [aws_internet_gateway.igw]
}
