# Stage 1: Build React application
FROM node:20-alpine AS build

WORKDIR /app

COPY package*.json ./

RUN npm install

COPY . .

RUN npm ls eslint eslint-plugin-jest eslint-config-react-app react-scripts || true

# Checking the contents of the /app directory and the public directory to ensure files are copied correctly
RUN ls -la /app && echo "Checking public directory" && ls -la /app/public

ARG REACT_APP_USER_SERVICE_URL=/user
ARG REACT_APP_PRODUCT_SERVICE_URL=/product
ARG REACT_APP_ORDER_SERVICE_URL=/order
ARG REACT_APP_CART_SERVICE_URL=/cart

ENV REACT_APP_USER_SERVICE_URL=$REACT_APP_USER_SERVICE_URL
ENV REACT_APP_PRODUCT_SERVICE_URL=$REACT_APP_PRODUCT_SERVICE_URL
ENV REACT_APP_CART_SERVICE_URL=$REACT_APP_CART_SERVICE_URL
ENV REACT_APP_ORDER_SERVICE_URL=$REACT_APP_ORDER_SERVICE_URL

RUN npm run build

# Stage 2: Serve the services using nginx

FROM nginx:alpine

COPY --from=build /app/build /usr/share/nginx/html

COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]

