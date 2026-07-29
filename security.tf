# --- SG Bastion Host : SEUL point d'entree SSH, depuis ton poste uniquement ---
resource "aws_security_group" "bastion" {
  name        = "tp-bastion-sg"
  description = "Bastion - SSH depuis le poste admin uniquement"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "SSH depuis mon poste (jamais 0.0.0.0/0)"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_ip]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = { Name = "tp-bastion-sg" }
}

# --- SG Reverse Proxy : HTTP/HTTPS depuis Internet, SSH depuis le Bastion seul ---
resource "aws_security_group" "rp" {
  name        = "tp-rp-sg"
  description = "Reverse proxy - public"
  vpc_id      = aws_vpc.main.id

  ingress {
    description = "HTTP depuis Internet"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    description = "HTTPS depuis Internet"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }
  ingress {
    description     = "SSH depuis le Bastion uniquement"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.bastion.id]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = { Name = "tp-rp-sg" }
}

# --- SG Serveur Web : HTTP depuis le RP, SSH depuis le Bastion. Rien d'autre. ---
resource "aws_security_group" "web" {
  name        = "tp-web-sg"
  description = "Web server - prive"
  vpc_id      = aws_vpc.main.id

  ingress {
    description     = "HTTP depuis le reverse proxy uniquement"
    from_port       = 80
    to_port         = 80
    protocol        = "tcp"
    security_groups = [aws_security_group.rp.id]
  }
  ingress {
    description     = "SSH depuis le Bastion uniquement"
    from_port       = 22
    to_port         = 22
    protocol        = "tcp"
    security_groups = [aws_security_group.bastion.id]
  }
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  tags = { Name = "tp-web-sg" }
}
