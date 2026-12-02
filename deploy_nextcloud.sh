#!/bin/bash
set -e

echo "============================================================"
echo "  AWS Learner Lab - Nextcloud 2-Tier Deployment"
echo "============================================================"
echo "Kopiere deine Credentials aus dem AWS Learner Lab (AWS Details -> Show):"
echo ""

read -p "AWS_ACCESS_KEY_ID: " AWS_ACCESS_KEY_ID
read -p "AWS_SECRET_ACCESS_KEY: " AWS_SECRET_ACCESS_KEY
read -p "AWS_SESSION_TOKEN: " AWS_SESSION_TOKEN
read -p "AWS Region [us-east-1]: " AWS_REGION
AWS_REGION=${AWS_REGION:-us-east-1}
read -p "Name deines EC2 KeyPairs [vockey]: " KEY_NAME
KEY_NAME=${KEY_NAME:-vockey}

export AWS_ACCESS_KEY_ID
export AWS_SECRET_ACCESS_KEY
export AWS_SESSION_TOKEN
export AWS_DEFAULT_REGION=$AWS_REGION

echo ""
echo "[1/6] Prüfe AWS Verbindung und ermittle Standard-VPC..."
VPC_ID=$(aws ec2 describe-vpcs --filters "Name=isDefault,Values=true" --query "Vpcs[0].VpcId" --output text)
VPC_CIDR=$(aws ec2 describe-vpcs --vpc-ids "$VPC_ID" --query "Vpcs[0].CidrBlock" --output text)
SUBNET_ID=$(aws ec2 describe-subnets --filters "Name=vpc-id,Values=$VPC_ID" --query "Subnets[0].SubnetId" --output text)

if [ "$VPC_ID" == "None" ] || [ -z "$VPC_ID" ]; then
    echo "Fehler: Keine Standard-VPC gefunden oder Tokens ungültig."
    exit 1
fi
echo "      VPC gefunden: $VPC_ID ($VPC_CIDR) | Subnet: $SUBNET_ID"

echo "[2/6] Ermittle aktuelles Ubuntu 24.04 LTS AMI..."
AMI_ID=$(aws ec2 describe-images \
    --owners 099720109477 \
    --filters "Name=name,Values=ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*" "Name=state,Values=available" \
    --query "sort_by(Images, &CreationDate)[-1].ImageId" \
    --output text)
echo "      AMI ID: $AMI_ID"

echo "[3/6] Erstelle Security Groups..."
SUFFIX=$RANDOM
DB_SG_NAME="nextcloud-db-sg-$SUFFIX"
WEB_SG_NAME="nextcloud-web-sg-$SUFFIX"

DB_SG_ID=$(aws ec2 create-security-group --group-name "$DB_SG_NAME" --description "Nextcloud MariaDB SG" --vpc-id "$VPC_ID" --query "GroupId" --output text)
WEB_SG_ID=$(aws ec2 create-security-group --group-name "$WEB_SG_NAME" --description "Nextcloud Webserver SG" --vpc-id "$VPC_ID" --query "GroupId" --output text)

# Regeln für DB-SG: SSH (22) und MySQL (3306) innerhalb der VPC
aws ec2 authorize-security-group-ingress --group-id "$DB_SG_ID" --protocol tcp --port 22 --cidr 0.0.0.0/0 > /dev/null
aws ec2 authorize-security-group-ingress --group-id "$DB_SG_ID" --protocol tcp --port 3306 --cidr "$VPC_CIDR" > /dev/null

# Regeln für Web-SG: SSH (22) und HTTP (80)
aws ec2 authorize-security-group-ingress --group-id "$WEB_SG_ID" --protocol tcp --port 22 --cidr 0.0.0.0/0 > /dev/null
aws ec2 authorize-security-group-ingress --group-id "$WEB_SG_ID" --protocol tcp --port 80 --cidr 0.0.0.0/0 > /dev/null

echo "      DB-SG: $DB_SG_ID | Web-SG: $WEB_SG_ID"

echo "[4/6] Generiere temporäre cloud-init Dateien..."
cat << 'EOF' > /tmp/cloud-init-db.yaml
#cloud-config
package_update: true
package_upgrade: true

packages:
  - mariadb-server

runcmd:
  - sed -i 's/^bind-address.*/bind-address = 0.0.0.0/' /etc/mysql/mariadb.conf.d/50-server.cnf
  - systemctl restart mariadb
  - systemctl enable mariadb
  - |
    mysql -u root <<MYSQL_EOF
    CREATE DATABASE IF NOT EXISTS nextcloud CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
    CREATE USER IF NOT EXISTS 'nc_user'@'%' IDENTIFIED BY 'NextcloudDb2026!';
    GRANT ALL PRIVILEGES ON nextcloud.* TO 'nc_user'@'%';
    FLUSH PRIVILEGES;
    MYSQL_EOF
  - |
    PRIVATE_IP=$(hostname -I | awk '{print $1}')
    echo "===================================================="
    echo "NEXTCLOUD DATENBANK-ZUGANGSDATEN (FUER WEB-INSTALLER)"
    echo "Datenbank-Benutzer: nc_user"
    echo "Datenbank-Passwort: NextcloudDb2026!"
    echo "Datenbank-Name:     nextcloud"
    echo "Datenbank-Host:     $PRIVATE_IP"
    echo "===================================================="
EOF

cat << 'EOF' > /tmp/cloud-init-web.yaml
#cloud-config
package_update: true
package_upgrade: true

packages:
  - apache2
  - libapache2-mod-php
  - php
  - php-mysql
  - php-gd
  - php-curl
  - php-mbstring
  - php-intl
  - php-xml
  - php-zip
  - php-bcmath
  - php-gmp
  - php-imagick
  - unzip
  - wget

write_files:
  - path: /etc/apache2/sites-available/nextcloud.conf
    content: |
      <VirtualHost *:80>
          DocumentRoot /var/www/nextcloud/
          ServerName nextcloud.local

          <Directory /var/www/nextcloud/>
              Require all granted
              AllowOverride All
              Options FollowSymLinks MultiViews

              <IfModule mod_dav.c>
                  Dav off
              </IfModule>
          </Directory>

          ErrorLog ${APACHE_LOG_DIR}/nextcloud_error.log
          CustomLog ${APACHE_LOG_DIR}/nextcloud_access.log combined
      </VirtualHost>

runcmd:
  - wget -q https://download.nextcloud.com/server/releases/latest.zip -O /tmp/nextcloud.zip
  - unzip -q /tmp/nextcloud.zip -d /var/www/
  - rm /tmp/nextcloud.zip
  - chown -R www-data:www-data /var/www/nextcloud/
  - a2dissite 000-default.conf
  - a2ensite nextcloud.conf
  - a2enmod rewrite headers env dir mime
  - systemctl restart apache2
  - systemctl enable apache2
EOF

echo "[5/6] Starte EC2-Instanz 1 (MariaDB Datenbankserver)..."
DB_INSTANCE_ID=$(aws ec2 run-instances \
    --image-id "$AMI_ID" \
    --count 1 \
    --instance-type t3.small \
    --key-name "$KEY_NAME" \
    --security-group-ids "$DB_SG_ID" \
    --subnet-id "$SUBNET_ID" \
    --associate-public-ip-address \
    --user-data file:///tmp/cloud-init-db.yaml \
    --tag-specifications 'ResourceType=instance,Tags=[{Key=Name,Value=Nextcloud-DB-Server}]' \
    --query "Instances[0].InstanceId" \
    --output text)

echo "[6/6] Starte EC2-Instanz 2 (Nextcloud Webserver)..."
WEB_INSTANCE_ID=$(aws ec2 run-instances \
    --image-id "$AMI_ID" \
    --count 1 \
    --instance-type t3.small \
    --key-name "$KEY_NAME" \
    --security-group-ids "$WEB_SG_ID" \
    --subnet-id "$SUBNET_ID" \
    --associate-public-ip-address \
    --user-data file:///tmp/cloud-init-web.yaml \
    --tag-specifications 'ResourceType=instance,Tags=[{Key=Name,Value=Nextcloud-Web-Server}]' \
    --query "Instances[0].InstanceId" \
    --output text)

rm -f /tmp/cloud-init-db.yaml /tmp/cloud-init-web.yaml

echo ""
echo "Warte auf Zuweisung der IP-Adressen..."
aws ec2 wait instance-running --instance-ids "$DB_INSTANCE_ID" "$WEB_INSTANCE_ID"

DB_PRIVATE_IP=$(aws ec2 describe-instances --instance-ids "$DB_INSTANCE_ID" --query "Reservations[0].Instances[0].PrivateIpAddress" --output text)
DB_PUBLIC_IP=$(aws ec2 describe-instances --instance-ids "$DB_INSTANCE_ID" --query "Reservations[0].Instances[0].PublicIpAddress" --output text)
WEB_PUBLIC_IP=$(aws ec2 describe-instances --instance-ids "$WEB_INSTANCE_ID" --query "Reservations[0].Instances[0].PublicIpAddress" --output text)

echo ""
echo "============================================================"
echo "  DEPLOYMENT GESTARTET! (Warte ca. 2-3 Minuten für cloud-init)"
echo "============================================================"
echo "Nextcloud URL:        http://$WEB_PUBLIC_IP"
echo "DB-Server Public IP:  $DB_PUBLIC_IP (für SSH / System Log)"
echo ""
echo "Daten für den Nextcloud Installationsassistenten:"
echo "  Datenbank-Benutzer: nc_user"
echo "  Datenbank-Passwort: NextcloudDb2026!"
echo "  Datenbank-Name:     nextcloud"
echo "  Datenbank-Host:     $DB_PRIVATE_IP"
echo "============================================================"