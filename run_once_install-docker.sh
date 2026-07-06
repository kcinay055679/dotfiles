#!/bin/bash
echo "Provisioning Docker via Official Convenience Script..."


sudo apt remove $(dpkg --get-selections docker.io docker-compose docker-doc podman-docker containerd runc | cut -f1)
# 2. Download and Run the Convenience Script
# Warning: Always inspect remote scripts before running in high-security environments.
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh

# 3. cleanup the script
rm get-docker.sh

sudo groupadd docker

# 4. Activate Docker for the current User (Rootless-feel)
# This adds the user to the docker group, removing the need for 'sudo docker'
sudo usermod -aG docker $USER

# 5. Activate changes for the current session explicitly
# This prevents the need to log out/log in immediately to test docker
newgrp docker

docker run --rm hello-world
echo "Docker is successfully running as non-root!"
