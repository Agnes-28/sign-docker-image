#!/bin/bash

set -euxo pipefail

# Update system packages
apt-get update -y
apt-get upgrade -y

# Install prerequisites
apt-get install -y \
  git \
  curl \
  ca-certificates \
  gnupg \
  unzip

# Configure Docker's official APT repository
install -m 0755 -d /etc/apt/keyrings

curl -fsSL https://download.docker.com/linux/ubuntu/gpg \
  -o /etc/apt/keyrings/docker.asc

chmod a+r /etc/apt/keyrings/docker.asc

echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu \
  $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}") stable" \
  > /etc/apt/sources.list.d/docker.list

# Install Docker
apt-get update -y

apt-get install -y \
  docker-ce \
  docker-ce-cli \
  containerd.io \
  docker-buildx-plugin \
  docker-compose-plugin

# Enable and start Docker
systemctl enable docker
systemctl start docker

# Allow ubuntu user to run Docker without sudo
usermod -aG docker ubuntu

# Install Helm
curl -fsSL https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-3 | bash

# Install kubectl
KUBECTL_VERSION=$(curl -fsSL https://dl.k8s.io/release/stable.txt)

curl -fsSLo /usr/local/bin/kubectl \
  "https://dl.k8s.io/release/${KUBECTL_VERSION}/bin/linux/amd64/kubectl"

chmod +x /usr/local/bin/kubectl

# Install Kind
KIND_VERSION=$(curl -fsSL \
  https://api.github.com/repos/kubernetes-sigs/kind/releases/latest \
  | grep '"tag_name":' \
  | head -n 1 \
  | cut -d '"' -f 4)

curl -fsSLo /usr/local/bin/kind \
  "https://kind.sigs.k8s.io/dl/${KIND_VERSION}/kind-linux-amd64"

chmod +x /usr/local/bin/kind

# Install AWS CLI v2
curl -fsSL "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" \
  -o /tmp/awscliv2.zip

unzip -q /tmp/awscliv2.zip -d /tmp

/tmp/aws/install --install-dir /usr/local/aws-cli \
  --bin-dir /usr/local/bin

rm -rf /tmp/aws /tmp/awscliv2.zip

aws --version

# Record installation completion
echo "Installation completed successfully" \
  > /var/log/bootstrap-complete.log
