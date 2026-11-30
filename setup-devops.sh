#!/bin/bash
echo "🐳 Criando arquivos de DevOps para o MercadoSmart..."

# 1. Dockerfile do Frontend
cat << 'EOF' > mercado-smart/Dockerfile
FROM node:20-alpine AS build
WORKDIR /app
COPY package*.json ./
RUN npm install
COPY . .
RUN npm run build

FROM nginx:alpine
COPY --from=build /app/dist /usr/share/nginx/html
COPY nginx.conf /etc/nginx/conf.d/default.conf
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
EOF

# 2. Configuração do Nginx (necessário para rotas do frontend)
cat << 'EOF' > mercado-smart/nginx.conf
server {
    listen 80;
    location / {
        root /usr/share/nginx/html;
        index index.html index.htm;
        try_files $uri $uri/ /index.html;
    }
}
EOF

# 3. Dockerfile do Backend
cat << 'EOF' > backend-mercado/Dockerfile
FROM maven:3.9.6-eclipse-temurin-21 AS build
WORKDIR /app
COPY pom.xml .
RUN mvn dependency:go-offline
COPY src ./src
RUN mvn clean package -DskipTests

FROM eclipse-temurin:21-jre-alpine
WORKDIR /app
COPY --from=build /app/target/backend-0.0.1-SNAPSHOT.jar app.jar
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]
EOF

# 4. Docker Compose na raiz
cat << 'EOF' > docker-compose.yml
version: '3.8'
services:
  backend:
    build: ./backend-mercado
    ports:
      - "8080:8080"
    environment:
      - SPRING_PROFILES_ACTIVE=prod

  frontend:
    build: ./mercado-smart
    ports:
      - "80:80"
    depends_on:
      - backend
EOF

# 5. Configuração do GitHub Actions (CI)
mkdir -p .github/workflows
cat << 'EOF' > .github/workflows/ci.yml
name: Pipeline de Integracao Continua (CI)

on:
  push:
    branches: [ "main" ]
  pull_request:
    branches: [ "main" ]

jobs:
  build-backend:
    name: 1. Build do Backend (Java)
    runs-on: ubuntu-latest
    steps:
      - name: Checkout do codigo-fonte
        uses: actions/checkout@v4

      - name: Configurar o ambiente (Java 21)
        uses: actions/setup-java@v4
        with:
          java-version: '21'
          distribution: 'temurin'
          cache: maven

      - name: Construir a aplicacao (Maven)
        run: |
          cd backend-mercado
          mvn clean install -DskipTests

  build-frontend:
    name: 2. Build do Frontend (Node)
    runs-on: ubuntu-latest
    steps:
      - name: Checkout do codigo-fonte
        uses: actions/checkout@v4

      - name: Configurar o ambiente (Node.js)
        uses: actions/setup-node@v4
        with:
          node-version: '20'
          cache: 'npm'
          cache-dependency-path: mercado-smart/package-lock.json

      - name: Construir a aplicacao (Vite)
        run: |
          cd mercado-smart
          npm install
          npm run build
EOF

echo "✅ Arquivos criados com sucesso!"
