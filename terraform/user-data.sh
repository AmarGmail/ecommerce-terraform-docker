#!/bin/bash
set -euxo pipefail

# Log all user-data execution output
exec > >(tee -a /var/log/ecommerce-user-data.log) 2>&1

echo "************ Ecommerce deployment started ************"

# 1. Install docker
apt-get update -y
apt-get install -y docker.io

systemctl enable docker
systemctl start docker

docker --version

# 2. Create docker network
docker network create ecommerce-network || true

# 3. Pull mongodb and application images from Docker-Hub
repository="amarjyotilahkar/ecommerce-terraform-docker"

# 3.a pull mongodb image
docker pull mongo:7

docker pull "${repository}:user-service-1.0"
docker pull "${repository}:product-service-1.0"
docker pull "${repository}:order-service-1.0"
docker pull "${repository}:cart-service-1.0"
docker pull "${repository}:frontend-1.0"

# 4. Run mongodb container
docker run -d \
  --name mongo \
  --network ecommerce-network \
  --restart unless-stopped \
  -v ecommerce-mongo-data:/data/db \
  mongo:7

# 5. Wait for mongodb to be ready
echo "Waiting for MongoDB to be ready..."

MONGO_READY=0

for i in $(seq 1 30); do
  #if docker exec mongo mongosh --quiet \
  #  --eval 'db.adminCommand({ ping: 1 })' | grep -q '"ok": 1'; then
  #  MONGO_READY=1
  #  break
  #fi
  if docker exec mongo mongosh --quiet \
  --eval 'quit(db.adminCommand({ ping: 1 }).ok ? 0 : 1)'; then
    MONGO_READY=1
    break
  fi

  echo "MongoDB not ready yet. Attempt $i/30"
  sleep 5
done

if [ "$MONGO_READY" -ne 1 ]; then
  echo "ERROR: MongoDB did not become ready. Exiting..."
  exit 1
fi

echo "MongoDB is ready."

# 6. Start User Service
docker run -d --name user-service \
  --network ecommerce-network \
  --restart unless-stopped \
  -e PORT=3001 \
  -e MONGODB_URI=mongodb://mongo:27017/ecommerce_users \
  "${repository}:user-service-1.0"

# 7. Start Product Service
docker run -d --name product-service \
  --network ecommerce-network \
  --restart unless-stopped \
  -e PORT=3002 \
  -e MONGODB_URI=mongodb://mongo:27017/ecommerce_products \
  "${repository}:product-service-1.0"

# 8. Start Cart Service
docker run -d --name cart-service \
  --network ecommerce-network \
  --restart unless-stopped \
  -e PORT=3003 \
  -e MONGODB_URI=mongodb://mongo:27017/ecommerce_carts \
  -e PRODUCT_SERVICE_URL=http://product-service:3002 \
  "${repository}:cart-service-1.0"

# 9. Start Order Service
docker run -d --name order-service \
  --network ecommerce-network \
  --restart unless-stopped \
  -e PORT=3004 \
  -e MONGODB_URI=mongodb://mongo:27017/ecommerce_orders \
  -e CART_SERVICE_URL=http://cart-service:3003 \
  -e PRODUCT_SERVICE_URL=http://product-service:3002 \
  -e USER_SERVICE_URL=http://user-service:3001 \
  "${repository}:order-service-1.0"

# 10. Start React frontend with Nginx
docker run -d \
  --name ecommerce-frontend \
  --network ecommerce-network \
  --restart unless-stopped \
  -p 80:80 \
  "${repository}:frontend-1.0"

echo "===== E-Commerce deployment completed ====="
docker ps
