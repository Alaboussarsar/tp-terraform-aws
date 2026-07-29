output "bastion_public_ip" {
  description = "IP publique du Bastion (point d'entree SSH)"
  value       = aws_instance.bastion.public_ip
}

output "reverse_proxy_public_ip" {
  description = "IP a ouvrir dans le navigateur et a envoyer sur Teams"
  value       = aws_eip.rp.public_ip
}

output "reverse_proxy_private_ip" {
  value = aws_instance.rp.private_ip
}

output "web_server_private_ip" {
  value = aws_instance.web.private_ip
}

# --- Commandes pretes a l'emploi (remplace labsuser.pem par ta cle) ---

output "ssh_bastion" {
  value = "ssh -i labsuser.pem ubuntu@${aws_instance.bastion.public_ip}"
}

output "ssh_web_via_bastion" {
  description = "SSH vers le serveur web, en rebondissant par le Bastion"
  value       = "ssh -i labsuser.pem -o ProxyCommand=\"ssh -i labsuser.pem -W ${var.web_private_ip}:22 ubuntu@${aws_instance.bastion.public_ip}\" ubuntu@${var.web_private_ip}"
}

output "scp_app_via_bastion" {
  description = "Copie de user-app.zip vers le serveur web via le Bastion"
  value       = "scp -i labsuser.pem -o ProxyCommand=\"ssh -i labsuser.pem -W ${var.web_private_ip}:22 ubuntu@${aws_instance.bastion.public_ip}\" user-app.zip ubuntu@${var.web_private_ip}:/home/ubuntu/"
}
