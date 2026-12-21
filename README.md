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
+ Cart Service communicates with Product Service using http://product-service:3002.
+ Order Service communicates with Cart Service using http://cart-service:3003.
+ Order Service communicates with Product Service using http://product-service:3002.
+ Order Service communicates with User Service using http://user-service:3001.

The frontend uses Nginx to reverse-proxy API requests to the corresponding backend services.

The MongoDB container is not exposed through a public host port.

## 5. Docker images

[docker images](screenshots/DockerContainers-All-Services.png)

[docker images in dockerhub](screenshots/DockerHub-push-images.png)

## 6. Repository Structure
[Repo Structure](screenshots/Directory-structure.png)



