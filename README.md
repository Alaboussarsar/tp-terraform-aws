# TP – Reverse Proxy + Serveur Web sur AWS (Terraform, AWS Academy)

Architecture deployee :

```
Internet --> [Reverse Proxy EC2]  (subnet public, nginx, 80/443)
                    |
             (reseau prive AWS)
                    |
             [Serveur Web EC2]     (subnet prive, 10.0.2.10, port 80)
```

Le serveur web n'a **pas** d'IP publique. Il n'est joignable que depuis le
reverse proxy (au niveau reseau ET au niveau security group). La sortie
Internet du serveur prive (pour `apt install`) passe par une NAT Gateway.

---

## 0. Les 4 pieges specifiques a AWS Academy Learner Lab

1. **Identifiants temporaires.** Ils contiennent un `aws_session_token` et
   **changent a chaque demarrage du lab**. Il faut les recopier a chaque fois
   (voir etape 2).
2. **Region imposee.** Learner Lab est bloque sur `us-east-1` (deja le defaut).
3. **Pas d'IAM.** Interdiction de creer des roles/users/policies. Ce projet
   n'en cree aucun : ne rajoute pas de `aws_iam_*`, ca ferait echouer le apply.
4. **Cle SSH.** On **reference** ta key pair existante via son *nom*
   (`key_name`), on ne la recree pas.

---

## 1. Prerequis locaux

- Terraform installe (`terraform -version`)
- Ton fichier `.pem` telecharge, avec les bons droits :
  ```bash
  chmod 400 ma-cle-lab.pem
  ```

## 2. Identifiants AWS (a refaire a CHAQUE session)

Dans AWS Academy : **Start Lab** (point vert) puis **AWS Details** ->
**AWS CLI: Show**. Copie le bloc affiche dans `~/.aws/credentials` :

```ini
[default]
aws_access_key_id     = ASIA...
aws_secret_access_key = ...
aws_session_token     = ...
```

> Si le lab se coupe et redemarre : recolle ce bloc, sinon Terraform renverra
> une erreur d'authentification.

## 3. Configurer les variables

```bash
cp terraform.tfvars.example terraform.tfvars
```
Edite `terraform.tfvars` :
- `key_name` = nom de ta key pair (EC2 > Network & Security > Key Pairs)
- `my_ip`    = `curl ifconfig.me` puis ajoute `/32`

## 4. Deployer

```bash
terraform init
terraform plan
terraform apply
```

A la fin, Terraform affiche l'IP publique du reverse proxy et les commandes
SSH/SCP toutes pretes.

## 5. Recuperer et deployer l'app (depuis Teams)

Telecharge l'app depuis Teams sur ta machine, puis copie-la vers le serveur
web **a travers** le reverse proxy (rebond SSH) :

```bash
scp -i ma-cle-lab.pem -o ProxyJump=ubuntu@<IP_RP> ./app.zip ubuntu@10.0.2.10:/home/ubuntu/
ssh -i ma-cle-lab.pem -o ProxyJump=ubuntu@<IP_RP> ubuntu@10.0.2.10
```
Puis sur le serveur web : installe les dependances, deploie l'app et sers-la
sur le **port 80** (nginx est deja installe et sert une page temoin par defaut,
a remplacer par ton app dans `/var/www/html/` ou via ta propre config).

Verif locale sur le serveur web :
```bash
curl http://localhost
```

## 6. Valider

- Ouvre `http://<IP_RP>` dans un navigateur : l'app doit s'afficher.
- Le serveur web n'a aucune IP publique -> impossible d'y acceder directement.
- Envoie `<IP_RP>` sur Teams (Partie 6 du TP).

## 7. Nettoyer (important pour le budget)

La NAT Gateway est **facturee a l'heure** meme lab arrete. Quand tu as fini :

```bash
terraform destroy
```

---

## Note budget / alternative sans NAT

Si tu veux eviter le cout de la NAT Gateway, tu peux placer le serveur web
dans le subnet public avec une IP publique mais un security group verrouille
au seul reverse proxy. L'exigence "pas accessible depuis Internet" reste
respectee (au niveau SG), mais l'architecture s'ecarte du schema "reseau prive"
du TP. La version actuelle (subnet prive + NAT) colle au schema demande.
