#!/bin/bash
set -euxo pipefail

# Log installation output
exec > >(tee -a /var/log/user-data.log) 2>&1

echo "Starting server setup..."

export DEBIAN_FRONTEND=noninteractive

# Update package lists
apt-get update -y

# Basic dependencies
apt-get install -y ca-certificates curl gnupg

# Docker
install -m 0755 -d /etc/apt/keyrings

curl -fsSL https://download.docker.com/linux/ubuntu/gpg \
  -o /etc/apt/keyrings/docker.asc

chmod a+r /etc/apt/keyrings/docker.asc

. /etc/os-release

echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu ${UBUNTU_CODENAME:-$VERSION_CODENAME} stable" \
  > /etc/apt/sources.list.d/docker.list

apt-get update -y

apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

systemctl enable docker
systemctl start docker

echo "Docker installed successfully."

# kubectl
KUBECTL_VERSION=$(curl -L -s https://dl.k8s.io/release/stable.txt)

curl -fsSLo /usr/local/bin/kubectl \
  "https://dl.k8s.io/release/${KUBECTL_VERSION}/bin/linux/amd64/kubectl"

chmod +x /usr/local/bin/kubectl

echo "kubectl installed successfully."

# Minikube

curl -fsSLo /tmp/minikube-linux-amd64 \
  https://storage.googleapis.com/minikube/releases/latest/minikube-linux-amd64

install /tmp/minikube-linux-amd64 /usr/local/bin/minikube
rm /tmp/minikube-linux-amd64

echo "Minikube installed successfully."


# Helm
curl -fsSL https://packages.buildkite.com/helm-linux/helm-debian/gpgkey \
  | gpg --dearmor -o /usr/share/keyrings/helm.gpg

echo "deb [signed-by=/usr/share/keyrings/helm.gpg] https://packages.buildkite.com/helm-linux/helm-debian/any any main" \
  > /etc/apt/sources.list.d/helm-stable-debian.list

apt-get update -y
apt-get install -y helm

echo "Helm installed successfully."

# Add ubuntu user to Docker group
usermod -aG docker ubuntu

minikube config set driver docker

echo "Installation completed successfully."

