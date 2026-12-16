#!/bin/bash
set -e

echo "============================================================"
echo "  AWS Learner Lab - Nextcloud Full Deployment (HTTP + HTTPS)"
echo "============================================================"

read -p "AWS_ACCESS_KEY_ID: " AWS_ACCESS_KEY_ID
read -p "AWS_SECRET_ACCESS_KEY: " AWS_SECRET_ACCESS_KEY
read -p "AWS_SESSION_TOKEN: " AWS_SESSION_TOKEN
read -p "AWS Region [us-east-1]: " AWS_REGION
AWS_REGION=${AWS_REGION:-us-east-1}
read -p "KeyPair Name (leer lassen falls ohne Key): " KEY_NAME

export AWS_ACCESS_KEY_ID
export AWS_SECRET_ACCESS_KEY
export AWS_SESSION_TOKEN
export AWS_DEFAULT_REGION=$AWS_REGION

# --- Zugangsdaten & Namen ---
RUN_ID=$(date +%s)
DB_SG_NAME="nextcloud-db-sg-${RUN_ID}"
WEB_SG_NAME="nextcloud-web-sg-${RUN_ID}"

DB_NAME="nextcloud_db"
DB_USER="nc_user"
DB_PASS="NcPass_$(tr -dc 'A-Za-z0-9' </dev/urandom | head -c 14)"
DB_ROOT_PASS="RootPass_$(tr -dc 'A-Za-z0-9' </dev/urandom | head -c 14)"

NC_ADMIN_USER="admin"
NC_ADMIN_PASS="AdminPass_$(tr -dc 'A-Za-z0-9' </dev/urandom | head -c 14)"

# --- Warte-Animation (Spinner) ---
spin_chars='|/-\\'

spinner_while_running() {
    local msg="$1"
    local pid="$2"
    local i=0

    tput civis 2>/dev/null || true
    trap 'tput cnorm 2>/dev/null || true' EXIT

    while kill -0 "$pid" 2>/dev/null; do
        local c="${spin_chars:$((i % ${#spin_chars})):1}"
        printf "\r\033[1;36m[%s]\033[0m %s" "$c" "$msg"
        i=$((i + 1))
        sleep 0.15
    done

    wait "$pid"
    local exit_code=$?

    tput cnorm 2>/dev/null || true
    trap - EXIT

    if [ "$exit_code" -eq 0 ]; then
        printf "\r\033[1;32m[✓]\033[0m %s\n" "$msg"
    else
        printf "\r\033[1;31m[✗]\033[0m %s (Fehlgeschlagen)\n" "$msg"
        return "$exit_code"
    fi
}

wait_for_nextcloud_ready() {
    local web_ip="$1"
    local timeout_sec="${2:-420}"
    local elapsed=0

    while [ "$elapsed" -lt "$timeout_sec" ]; do
        if curl -sk --max-time 4 "https://${web_ip}/" | grep -qiE "nextcloud|oc-container|config\.php|setup|install" || \
           curl -s  --max-time 4 "http://${web_ip}/"  | grep -qiE "nextcloud|oc-container|config\.php|setup|install"; then
            return 0
        fi
        sleep 3
        elapsed=$((elapsed + 3))
    done

    return 1
}

# --- Ubuntu 24.04 LTS AMI ermitteln ---
AMI_ID=$(aws ec2 describe-images \
    --owners 099720109477 \
    --filters "Name=name,Values=ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*" \
              "Name=state,Values=available" \
    --query "sort_by(Images, &CreationDate)[-1].ImageId" \
    --output text)

VPC_ID=$(aws ec2 describe-vpcs \
    --filters "Name=is-default,Values=true" \
    --query "Vpcs[0].VpcId" \
    --output text)

echo ""
echo "[1/5] Erstelle Security Groups in VPC ${VPC_ID}..."
DB_SG_ID=$(aws ec2 create-security-group \
    --group-name "$DB_SG_NAME" \
    --description "Nextcloud MariaDB Security Group" \
    --vpc-id "$VPC_ID" \
    --query "GroupId" \
    --output text)

WEB_SG_ID=$(aws ec2 create-security-group \
    --group-name "$WEB_SG_NAME" \
    --description "Nextcloud Web Security Group" \
    --vpc-id "$VPC_ID" \
    --query "GroupId" \
    --output text)

aws ec2 authorize-security-group-ingress --group-id "$WEB_SG_ID" --protocol tcp --port 22  --cidr 0.0.0.0/0 > /dev/null
aws ec2 authorize-security-group-ingress --group-id "$WEB_SG_ID" --protocol tcp --port 80  --cidr 0.0.0.0/0 > /dev/null
aws ec2 authorize-security-group-ingress --group-id "$WEB_SG_ID" --protocol tcp --port 443 --cidr 0.0.0.0/0 > /dev/null
aws ec2 authorize-security-group-ingress --group-id "$DB_SG_ID"  --protocol tcp --port 3306 --source-group "$WEB_SG_ID" > /dev/null

# --- Cloud-Init für DB-Instanz ---
cat <<EOF > /tmp/nc_db_cloud_init.yaml
#cloud-config
package_update: true
packages:
  - mariadb-server
runcmd:
  - sed -i 's/^bind-address.*/bind-address = 0.0.0.0/' /etc/mysql/mariadb.conf.d/50-server.cnf
  - systemctl restart mariadb
  - mysql -u root -e "ALTER USER 'root'@'localhost' IDENTIFIED BY '${DB_ROOT_PASS}';"
  - mysql -u root -p'${DB_ROOT_PASS}' -e "CREATE DATABASE IF NOT EXISTS ${DB_NAME} CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;"
  - mysql -u root -p'${DB_ROOT_PASS}' -e "CREATE USER IF NOT EXISTS '${DB_USER}'@'%' IDENTIFIED BY '${DB_PASS}';"
  - mysql -u root -p'${DB_ROOT_PASS}' -e "GRANT ALL PRIVILEGES ON ${DB_NAME}.* TO '${DB_USER}'@'%';"
  - mysql -u root -p'${DB_ROOT_PASS}' -e "FLUSH PRIVILEGES;"
EOF

echo "[2/5] Starte DB-Instanz..."
KEY_ARG=()
if [ -n "$KEY_NAME" ]; then
    KEY_ARG=(--key-name "$KEY_NAME")
fi

DB_INSTANCE_ID=$(aws ec2 run-instances \
    --image-id "$AMI_ID" \
    --instance-type t3.small \
    --security-group-ids "$DB_SG_ID" \
    "${KEY_ARG[@]}" \
    --user-data file:///tmp/nc_db_cloud_init.yaml \
    --tag-specifications "ResourceType=instance,Tags=[{Key=Name,Value=Nextcloud-DB-Server}]" \
    --query "Instances[0].InstanceId" \
    --output text)

aws ec2 wait instance-running --instance-ids "$DB_INSTANCE_ID"
DB_PRIVATE_IP=$(aws ec2 describe-instances \
    --instance-ids "$DB_INSTANCE_ID" \
    --query "Reservations[0].Instances[0].PrivateIpAddress" \
    --output text)

# --- Cloud-Init für Web-Instanz ---
cat <<EOF > /tmp/nc_web_cloud_init.yaml
#cloud-config
package_update: true
packages:
  - apache2
  - unzip
  - wget
  - ssl-cert
  - php8.3
  - php8.3-mysql
  - php8.3-xml
  - php8.3-mbstring
  - php8.3-curl
  - php8.3-zip
  - php8.3-gd
  - php8.3-intl
  - php8.3-bcmath
  - libapache2-mod-php8.3
write_files:
  - path: /etc/apache2/conf-available/nextcloud.conf
    content: |
      <Directory /var/www/nextcloud/>
          Require all granted
          AllowOverride All
          Options FollowSymLinks MultiViews
      </Directory>
runcmd:
  - wget -q https://download.nextcloud.com/server/releases/latest.zip -O /tmp/nextcloud.zip
  - unzip -q /tmp/nextcloud.zip -d /var/www/
  - rm -f /tmp/nextcloud.zip
  - chown -R www-data:www-data /var/www/nextcloud/
  - sed -i 's|DocumentRoot /var/www/html.*|DocumentRoot /var/www/nextcloud/|' /etc/apache2/sites-available/000-default.conf
  - sed -i 's|DocumentRoot /var/www/html.*|DocumentRoot /var/www/nextcloud/|' /etc/apache2/sites-available/default-ssl.conf
  - a2enmod ssl rewrite headers env dir mime
  - a2ensite default-ssl
  - a2enconf nextcloud
  - systemctl restart apache2
EOF

echo "[3/5] Starte Web-Instanz..."
WEB_INSTANCE_ID=$(aws ec2 run-instances \
    --image-id "$AMI_ID" \
    --instance-type t3.small \
    --security-group-ids "$WEB_SG_ID" \
    "${KEY_ARG[@]}" \
    --user-data file:///tmp/nc_web_cloud_init.yaml \
    --tag-specifications "ResourceType=instance,Tags=[{Key=Name,Value=Nextcloud-Web-Server}]" \
    --query "Instances[0].InstanceId" \
    --output text)

rm -f /tmp/nc_db_cloud_init.yaml /tmp/nc_web_cloud_init.yaml

aws ec2 wait instance-running --instance-ids "$WEB_INSTANCE_ID"
WEB_PUBLIC_IP=$(aws ec2 describe-instances \
    --instance-ids "$WEB_INSTANCE_ID" \
    --query "Reservations[0].Instances[0].PublicIpAddress" \
    --output text)

echo "[4/5] Warte auf vollständigen Systemstart und Nextcloud..."
aws ec2 wait instance-status-ok --instance-ids "$DB_INSTANCE_ID" "$WEB_INSTANCE_ID" &
spinner_while_running "Warte auf AWS EC2 Status-Checks..." $!

wait_for_nextcloud_ready "$WEB_PUBLIC_IP" 420 &
spinner_while_running "Warte bis Nextcloud auf https://${WEB_PUBLIC_IP} bereit ist..." $!

echo "[5/5] Bereit!"
echo ""
echo "============================================================"
echo "  NEXTCLOUD IST HOCHGEFAHREN - ZUGANGSDATEN"
echo "============================================================"
echo "  Web-URL (HTTPS) : https://${WEB_PUBLIC_IP}"
echo "  Web-URL (HTTP)  : http://${WEB_PUBLIC_IP}"
echo "  Web-Instanz ID  : ${WEB_INSTANCE_ID}"
echo "  DB-Instanz ID   : ${DB_INSTANCE_ID}"
echo "  DB Private IP   : ${DB_PRIVATE_IP}"
echo "  Datenbankname   : ${DB_NAME}"
echo "  DB-Benutzer     : ${DB_USER}"
echo "  DB-Passwort     : ${DB_PASS}"
echo "  DB Root-Passw.  : ${DB_ROOT_PASS}"
echo "  Nextcloud Admin : ${NC_ADMIN_USER}"
echo "  Admin-Passwort  : ${NC_ADMIN_PASS}"
echo "============================================================"
echo "Hinweis: Beim ersten Aufruf über https:// im Browser"
echo "die Zertifikatswarnung bestätigen und im Setup die"
echo "DB-Daten (Host: ${DB_PRIVATE_IP}) eintragen."
