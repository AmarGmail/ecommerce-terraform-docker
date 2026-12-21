# E-Commerce Microservices Application Deployment using Docker and Terraform in AWS
The project demonstrate 

    - multi-service application containerization, 
    - communication between microservices using docker networking,
    - infrastructure provisioning using Terraform in AWS,
    - automated application depolyment using EC2 user data.

GITHUB: https://github.com/AmarGmail/ecommerce-terraform-docker

Docker Hub: https://hub.docker.com/r/amarjyotilahkar/ecommerce-terraform-docker

## 1. Project outcome

[Final outcome using ec2 public URL](screenshots/Final-outcome-ec2-public-url.png)

Project objectives:
- Containerize the frontend and backend application services using Docker.

- Deploy multiple application services using a shared Docker network.

- Configure communication between backend services.

- Use MongoDB as the persistent database.

- Publish application images to Docker Hub.

- Provision AWS infrastructure using Terraform.

- Automate application deployment using EC2 user data.

- Validate application availability and service health.

## 2. Architecture
## 🏗️Application architecture


All six containers run on a single EC2 instance and communicate over the Docker network ecommerce-network. **Except nginx container which reverse-proxying, all other application conatiners are NOT exposed ouside docker environment.**

flowchart
    
```
    Internet --> IGW
    IGW --> VPC
    VPC --> SUB
    SUB --> SG
    SG --> EC2
    EC2 --> DOCKER

    DOCKER --> FE[Frontend / Nginx]
    DOCKER --> BE[Four Node.js Services]
    DOCKER --> MDB[(MongoDB)]
```
Terraform provisions the VPC, public subnet, Internet Gateway, public route table, security group, and EC2 instance.

Where as EC2 [user-data.sh](terraform/user-data.sh) script is used to -
```
 # 1. Install docker
 # 2. Create docker network
 # 3. Pull mongodb and application images from Docker-Hub
 # 4. Run mongodb container
 # 5. Wait for mongodb to be ready
 # 6. Start User Service
 # 7. Start Product Service
 # 8. Start Cart Service
 # 9. Start Order Service
 # 10. Start React frontend with Nginx
```

Note:
Only the frontend Nginx container publishes a port on the EC2 host (port 80). The four backend service containers and MongoDB do NOT publish any host ports; they communicate internally over the shared Docker network, ecommerce-network.

## 3. Technology Stack

| Component                 | Technology       |
|---------------------------|------------------|
| Frontend                  | React.js         |
| Webserver/reverse proxy   | nginx            |
| Backend                   | Node.js,express  |
| Database                  | MongoDB          |
| Web Server                | Nginx            |
| Containerization          | Docker           |
| Cloud platform            | AWS              |
| Compute                   | EC2              |
| Operating system          | Ubuntu 24.04     |
| Image registry            | Docker Hub       |
| Source control            | Git/GitHub       |


## 4. Application Component

| Component| Container name| Port | Database |
|----------|---------------|------|----------|
| Frontend | ecommerce-frontend| 80 | - |
| User Service| user-service | 3001 |ecommerce_users |
| Product Service | product-service | 3002 |ecommerce_products|
| Cart Service | cart-service | 3003 |ecommerce_cart |
| Order Service | order-service | 3004 | ecommerce_orders|
| MongoDB | mongo | 27017 | Multiple Databases|

## Service communication

The services communicate using Docker container DNS names on the shared Docker network.
+ Cart Service communicates with Product Service using http endpount: - product-service:3002.
+ Order Service communicates with Cart Service using http endpoint:- cart-service:3003.
+ Order Service communicates with Product Service using http endpoint: - product-service:3002.
+ Order Service communicates with User Service using http endpoint: - user-service:3001.

The frontend uses Nginx to reverse-proxy API requests to the corresponding backend services.


## 5. Docker images

Create identical [Dockerfile](application/backend/user-service/Dockerfile) for each of the four backend application services.

The Frontend [Dockerfile](application/frontend/Dockerfile) have two stages - 
```
# Stage 1: Build React application
# Stage 2: Serve the services using nginx
```


[docker images](screenshots/DockerContainers-All-Services.png)

[Docker backend container health check](screenshots/DockerContainer-HealthCheck-All.png)

[Run the frontend container and verify the logs](screenshots/DockerRun-Container-frontend-service.png)

[Login to Docker Hub and tag the images to be pushed to docker hub](screenshots/DockerHub-Auth-TAG-images.png)

[docker images pushed to dockerhub](screenshots/DockerHub-push-images.png)

## 6. Repository Structure
[Repo Structure](screenshots/Directory-structure.png)


## 7. AWS infrastructure provisioning using terraform

Terraform configuration files - 

**[variables.tf](terraform/variables.tf)** - aws_profile, aws_region, key_pair_name, instance_type, ssh_ingress_cidr, docker_image_repository

**[providers.tf](terraform/providers.tf)** - AWS provider only

**[main.tf](terraform/main.tf)** - Define VPC, Subnet, Internet Gateway, Route Table, Security Group, EC2 instance

**[security-groups.tf](terraform/security-groups.tf)** - Security group for ecommerce application, SSH from administrator IP only, HTTP frontend access from anywhere, Internal application traffic(3001-3004), Internal MongoDB traffic(27017), Allow outbound traffic(allowed to pull application images from dockerhub, mongodb, docker installation, ubuntu updates etc)

**terraform.tfstate - NOT pushed to github
ecommerce.tfplan - The saved execution plan file NOT pushed to github**


[Initilize terraform](screenshots/Terraform-initilize.png)

[Format terraform files, validate, and save the execution plan output](screenshots/Terraform-Validate-save-plan.png)

[perform terraform apply using the saved plan](screenshots/Terraform-apply.png)

[Review terraform output and login to EC2 instance](screenshots/Terraform_output.png)



## 8. Validate application in AWS

The logs generated by [user-data.sh](logs/ecommerce-user-data.log) scipt

[Frontend service status](screenshots/AWS-EC2-Frontend-service-status.png)

[Backend service status](screenshots/AWS-EC2-Backend-service-status.png)

[Create an user and navigate to product page using EC2 public URL](screenshots/Final-Validation-Product-page.png)


## 9. Few noted issues and fixes

The docker build for frontend container failed on first attempt due to version conflicts of eslint and jest
```
1.445 Creating an optimized production build...
8.991 Failed to compile.
8.991
8.992 [eslint] package.json » eslint-config-react-app/jest#overrides[0]:
8.992   Environment key "jest/globals" is unknown

```

This being rectified by installing npm locally from [frontend directory](application/frontend/package-lock.json) thereby generating the package-lock.json file to be used during docker build step for frontend.
With a committed lockfile we have a better reproducible dependencey process.

## 10. The final step of this exercise is to wipeout the infrastructure

[Terraform destroy](screenshots/Terraform-destroy.png)
