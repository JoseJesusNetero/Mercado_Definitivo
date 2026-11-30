#!/bin/bash
echo "🐳 Criando arquivos de DevOps..."

# 1. Dockerfile do Backend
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

# 2. Dockerfile do Frontend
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

# 3. Nginx config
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

# 4. Docker Compose (na raiz)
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

# 5. SonarQube Configuração (na raiz)
cat << 'EOF' > sonar-project.properties
sonar.projectKey=JoseJesusNetero_Site_Dooveras_V2
sonar.organization=josejesusnetero
sonar.sources=backend-mercado/src, mercado-smart/src
sonar.java.binaries=backend-mercado/target/classes
EOF

# 6. GitHub Actions Workflow
mkdir -p .github/workflows
cat << 'EOF' > .github/workflows/ci.yml
name: Pipeline CI e Qualidade

on:
  push:
    branches: [ "main" ]
  pull_request:
    branches: [ "main" ]

jobs:
  build-backend:
    name: Build Backend (Java)
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Configurar Java 21
        uses: actions/setup-java@v4
        with:
          java-version: '21'
          distribution: 'temurin'
          cache: maven
      - name: Build com Maven
        run: cd backend-mercado && mvn clean install -DskipTests

  build-frontend:
    name: Build Frontend (Node)
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Configurar Node.js
        uses: actions/setup-node@v4
        with:
          node-version: '20'
          cache: 'npm'
          cache-dependency-path: mercado-smart/package-lock.json
      - name: Instalar e Buildar
        run: cd mercado-smart && npm install && npm run build

  analise-sonar:
    name: Análise SonarQube
    runs-on: ubuntu-latest
    needs: [build-backend, build-frontend]
    steps:
      - uses: actions/checkout@v4
        with:
          fetch-depth: 0
      - name: Configurar Java
        uses: actions/setup-java@v4
        with:
          java-version: '21'
          distribution: 'temurin'
      - name: SonarCloud Scan
        uses: SonarSource/sonarcloud-github-action@master
        env:
          GITHUB_TOKEN: \${{ secrets.GITHUB_TOKEN }}
          SONAR_TOKEN: \${{ secrets.SONAR_TOKEN }}
EOF

echo "✅ Todos os arquivos de DevOps foram criados nos lugares corretos!"
