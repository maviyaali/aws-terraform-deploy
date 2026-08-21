#!/bin/bash
set -e

# --- Install Docker ---
apt-get update -y
apt-get install -y ca-certificates curl gnupg git
install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
chmod a+r /etc/apt/keyrings/docker.asc
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu \
  $(. /etc/os-release && echo "$VERSION_CODENAME") stable" | tee /etc/apt/sources.list.d/docker.list > /dev/null
apt-get update -y
apt-get install -y docker-ce docker-ce-cli containerd.io docker-compose-plugin
systemctl enable docker
systemctl start docker

# --- Pull and run the app ---
# Replace this with your actual repo once it's public/private with a deploy key
git clone https://github.com/maviyaali/Wireframe-to-code.git /opt/app
cd /opt/app

# Write runtime env vars. Secrets are injected by Terraform at boot time via
# templatefile() — for production, use AWS SSM Parameter Store instead.
cat > .env <<EOF
DATABASE_URL=postgresql://${db_username}:${db_password}@${db_host}:5432/${db_name}
NODE_ENV=production
EOF

docker build -t wireframe-to-code .
docker run -d \
  --name wireframe-app \
  --restart unless-stopped \
  --env-file .env \
  -p 3000:3000 \
  wireframe-to-code
