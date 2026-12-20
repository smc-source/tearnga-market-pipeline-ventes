#!/bin/bash
# -----------------------------------------------------------------------------
# installer_serveur_ssh.sh : prépare le SERVEUR Solar Dev à recevoir les fichiers
# du client par SSH / SCP. À lancer UNE fois, avec sudo :
#     sudo ./scripts/installer_serveur_ssh.sh
# Ce qu'il fait :
#   1. installe et démarre le serveur SSH (openssh-server)
#   2. crée l'utilisateur "depot" : le SEUL compte que le client utilise
#   3. crée le dossier de réception /srv/solardev/entrant
#      (depot peut y déposer, le pipeline peut y lire, personne d'autre n'y accède)
#   4. ouvre le port 22 si le pare-feu ufw est actif
# -----------------------------------------------------------------------------
set -e
if [ "$(id -u)" -ne 0 ] || [ -z "$SUDO_USER" ]; then
    echo "À lancer avec sudo :  sudo ./scripts/installer_serveur_ssh.sh"
    exit 1
fi
PROPRIETAIRE="$SUDO_USER"      # votre compte : c'est lui qui fait tourner le pipeline
DEPOT="depot"
RECEPTION="/srv/solardev/entrant"

echo "== 1. Serveur SSH"
apt install -y openssh-server
systemctl enable --now ssh

echo "== 2. Utilisateur $DEPOT (groupe ventes)"
groupadd -f ventes
if id "$DEPOT" >/dev/null 2>&1; then
    usermod -aG ventes "$DEPOT"
    echo "L'utilisateur $DEPOT existe déjà."
else
    useradd -m -s /bin/bash -G ventes "$DEPOT"
    echo "Choisissez un mot de passe pour $DEPOT (il ne servira qu'une fois, pour copier la clé SSH) :"
    passwd "$DEPOT"
fi

echo "== 3. Dossier de réception $RECEPTION"
mkdir -p "$RECEPTION"
chown "$PROPRIETAIRE":ventes /srv/solardev "$RECEPTION"
chmod 755 /srv/solardev
chmod 2770 "$RECEPTION"        # rwx pour vous et le groupe ventes, rien pour les autres
ln -sfn "$RECEPTION" "/home/$DEPOT/entrant"     # raccourci : depot@serveur:entrant/
chown -h "$DEPOT":"$DEPOT" "/home/$DEPOT/entrant"

echo "== 4. Pare-feu"
if command -v ufw >/dev/null && ufw status | grep -q "Status: active"; then
    ufw allow OpenSSH
else
    echo "Pare-feu ufw inactif : rien à faire."
fi

echo
echo "Serveur prêt. Donnez au client l'adresse IP ci-dessous :"
hostname -I
ls -ld "$RECEPTION"
