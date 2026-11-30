#!/bin/bash
echo "☕ Criando a estrutura completa do Backend Java..."

# Criando as pastas
mkdir -p backend-mercado/src/main/java/com/mercadosmart/backend/model
mkdir -p backend-mercado/src/main/java/com/mercadosmart/backend/repository
mkdir -p backend-mercado/src/main/java/com/mercadosmart/backend/security
mkdir -p backend-mercado/src/main/java/com/mercadosmart/backend/controller
mkdir -p backend-mercado/src/main/resources

cat << 'EOF' > backend-mercado/pom.xml
<?xml version="1.0" encoding="UTF-8"?>
<project xmlns="http://maven.apache.org/POM/4.0.0" xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance"
         xsi:schemaLocation="http://maven.apache.org/POM/4.0.0 https://maven.apache.org/xsd/maven-4.0.0.xsd">
    <modelVersion>4.0.0</modelVersion>
    <parent>
        <groupId>org.springframework.boot</groupId>
        <artifactId>spring-boot-starter-parent</artifactId>
        <version>3.2.4</version>
        <relativePath/>
    </parent>
    <groupId>com.mercadosmart</groupId>
    <artifactId>backend</artifactId>
    <version>0.0.1-SNAPSHOT</version>
    <name>backend</name>
    <properties><java.version>21</java.version></properties>
    <dependencies>
        <dependency><groupId>org.springframework.boot</groupId><artifactId>spring-boot-starter-web</artifactId></dependency>
        <dependency><groupId>org.springframework.boot</groupId><artifactId>spring-boot-starter-security</artifactId></dependency>
        <dependency><groupId>org.springframework.boot</groupId><artifactId>spring-boot-starter-data-jpa</artifactId></dependency>
        <dependency><groupId>com.h2database</groupId><artifactId>h2</artifactId><scope>runtime</scope></dependency>
        <dependency><groupId>io.jsonwebtoken</groupId><artifactId>jjwt-api</artifactId><version>0.12.5</version></dependency>
        <dependency><groupId>io.jsonwebtoken</groupId><artifactId>jjwt-impl</artifactId><version>0.12.5</version><scope>runtime</scope></dependency>
        <dependency><groupId>io.jsonwebtoken</groupId><artifactId>jjwt-jackson</artifactId><version>0.12.5</version><scope>runtime</scope></dependency>
    </dependencies>
    <build>
        <plugins>
            <plugin><groupId>org.springframework.boot</groupId><artifactId>spring-boot-maven-plugin</artifactId></plugin>
        </plugins>
    </build>
</project>
EOF

cat << 'EOF' > backend-mercado/src/main/resources/application.properties
spring.datasource.url=jdbc:h2:mem:mercadodb
spring.datasource.driverClassName=org.h2.Driver
spring.datasource.username=sa
spring.datasource.password=
spring.jpa.database-platform=org.hibernate.dialect.H2Dialect
spring.h2.console.enabled=true
jwt.secret=MinhaChaveSuperSecretaParaJWTComMaisDe32Caracteres!
jwt.expiration=86400000
EOF

cat << 'EOF' > backend-mercado/src/main/java/com/mercadosmart/backend/BackendApplication.java
package com.mercadosmart.backend;
import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
@SpringBootApplication
public class BackendApplication {
    public static void main(String[] args) { SpringApplication.run(BackendApplication.class, args); }
}
EOF

cat << 'EOF' > backend-mercado/src/main/java/com/mercadosmart/backend/model/Distribuidora.java
package com.mercadosmart.backend.model;
import jakarta.persistence.*;
@Entity
public class Distribuidora {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY) private Long id;
    @Column(unique = true, nullable = false) private String email;
    @Column(nullable = false) private String senha;
    private String nome;
    public Long getId() { return id; } public void setId(Long id) { this.id = id; }
    public String getEmail() { return email; } public void setEmail(String email) { this.email = email; }
    public String getSenha() { return senha; } public void setSenha(String senha) { this.senha = senha; }
    public String getNome() { return nome; } public void setNome(String nome) { this.nome = nome; }
}
EOF

cat << 'EOF' > backend-mercado/src/main/java/com/mercadosmart/backend/model/Produto.java
package com.mercadosmart.backend.model;
import jakarta.persistence.*;
@Entity
public class Produto {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY) private Long id;
    private String nome; private Double preco;
    @ManyToOne @JoinColumn(name = "distribuidora_id") private Distribuidora distribuidora;
    public Long getId() { return id; } public void setId(Long id) { this.id = id; }
    public String getNome() { return nome; } public void setNome(String nome) { this.nome = nome; }
    public Double getPreco() { return preco; } public void setPreco(Double preco) { this.preco = preco; }
    public Distribuidora getDistribuidora() { return distribuidora; } public void setDistribuidora(Distribuidora distribuidora) { this.distribuidora = distribuidora; }
}
EOF

cat << 'EOF' > backend-mercado/src/main/java/com/mercadosmart/backend/repository/DistribuidoraRepository.java
package com.mercadosmart.backend.repository;
import com.mercadosmart.backend.model.Distribuidora;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.Optional;
public interface DistribuidoraRepository extends JpaRepository<Distribuidora, Long> { Optional<Distribuidora> findByEmail(String email); }
EOF

cat << 'EOF' > backend-mercado/src/main/java/com/mercadosmart/backend/repository/ProdutoRepository.java
package com.mercadosmart.backend.repository;
import com.mercadosmart.backend.model.Produto;
import com.mercadosmart.backend.model.Distribuidora;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
public interface ProdutoRepository extends JpaRepository<Produto, Long> { List<Produto> findByDistribuidora(Distribuidora distribuidora); }
EOF

cat << 'EOF' > backend-mercado/src/main/java/com/mercadosmart/backend/security/JwtService.java
package com.mercadosmart.backend.security;
import com.mercadosmart.backend.model.Distribuidora;
import io.jsonwebtoken.Jwts; import io.jsonwebtoken.security.Keys;
import org.springframework.beans.factory.annotation.Value; import org.springframework.stereotype.Service;
import java.util.Date;
@Service
public class JwtService {
    @Value("${jwt.secret}") private String secretKey;
    @Value("${jwt.expiration}") private long jwtExpiration;
    public String gerarToken(Distribuidora distribuidora) {
        return Jwts.builder().setSubject(distribuidora.getEmail()).claim("nome", distribuidora.getNome())
            .setIssuedAt(new Date()).setExpiration(new Date(System.currentTimeMillis() + jwtExpiration))
            .signWith(Keys.hmacShaKeyFor(secretKey.getBytes())).compact();
    }
    public String extrairEmail(String token) {
        return Jwts.parserBuilder().setSigningKey(Keys.hmacShaKeyFor(secretKey.getBytes())).build().parseClaimsJws(token).getBody().getSubject();
    }
    public boolean validarToken(String token) {
        try { Jwts.parserBuilder().setSigningKey(Keys.hmacShaKeyFor(secretKey.getBytes())).build().parseClaimsJws(token); return true; } 
        catch (Exception e) { return false; }
    }
}
EOF

cat << 'EOF' > backend-mercado/src/main/java/com/mercadosmart/backend/security/JwtAuthenticationFilter.java
package com.mercadosmart.backend.security;
import com.mercadosmart.backend.model.Distribuidora;
import com.mercadosmart.backend.repository.DistribuidoraRepository;
import jakarta.servlet.FilterChain; import jakarta.servlet.ServletException;
import jakarta.servlet.http.HttpServletRequest; import jakarta.servlet.http.HttpServletResponse;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.security.authentication.UsernamePasswordAuthenticationToken;
import org.springframework.security.core.context.SecurityContextHolder;
import org.springframework.stereotype.Component;
import org.springframework.web.filter.OncePerRequestFilter;
import java.io.IOException; import java.util.Collections;
@Component
public class JwtAuthenticationFilter extends OncePerRequestFilter {
    @Autowired private JwtService jwtService;
    @Autowired private DistribuidoraRepository repository;
    @Override
    protected void doFilterInternal(HttpServletRequest request, HttpServletResponse response, FilterChain filterChain) throws ServletException, IOException {
        String authHeader = request.getHeader("Authorization");
        if (authHeader == null || !authHeader.startsWith("Bearer ")) { filterChain.doFilter(request, response); return; }
        String jwt = authHeader.substring(7);
        if (jwtService.validarToken(jwt)) {
            String email = jwtService.extrairEmail(jwt);
            Distribuidora distribuidora = repository.findByEmail(email).orElse(null);
            if (distribuidora != null) {
                UsernamePasswordAuthenticationToken authToken = new UsernamePasswordAuthenticationToken(distribuidora, null, Collections.emptyList());
                SecurityContextHolder.getContext().setAuthentication(authToken);
            }
        }
        filterChain.doFilter(request, response);
    }
}
EOF

cat << 'EOF' > backend-mercado/src/main/java/com/mercadosmart/backend/security/SecurityConfig.java
package com.mercadosmart.backend.security;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.context.annotation.Bean; import org.springframework.context.annotation.Configuration;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.config.annotation.web.configuration.EnableWebSecurity;
import org.springframework.security.config.http.SessionCreationPolicy;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder; import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.web.SecurityFilterChain;
import org.springframework.security.web.authentication.UsernamePasswordAuthenticationFilter;
import org.springframework.web.cors.CorsConfiguration; import org.springframework.web.cors.CorsConfigurationSource; import org.springframework.web.cors.UrlBasedCorsConfigurationSource;
import java.util.Arrays;
@Configuration @EnableWebSecurity
public class SecurityConfig {
    @Autowired private JwtAuthenticationFilter jwtAuthFilter;
    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {
        http.csrf(csrf -> csrf.disable()).cors(cors -> cors.configurationSource(corsConfigurationSource()))
            .sessionManagement(session -> session.sessionCreationPolicy(SessionCreationPolicy.STATELESS))
            .authorizeHttpRequests(auth -> auth.requestMatchers("/api/auth/**", "/h2-console/**").permitAll().anyRequest().authenticated())
            .addFilterBefore(jwtAuthFilter, UsernamePasswordAuthenticationFilter.class);
        http.headers(headers -> headers.frameOptions(frame -> frame.disable()));
        return http.build();
    }
    @Bean
    public CorsConfigurationSource corsConfigurationSource() {
        CorsConfiguration config = new CorsConfiguration();
        config.setAllowedOrigins(Arrays.asList("http://localhost:5173"));
        config.setAllowedMethods(Arrays.asList("GET", "POST", "PUT", "DELETE", "OPTIONS"));
        config.setAllowedHeaders(Arrays.asList("*")); config.setAllowCredentials(true);
        UrlBasedCorsConfigurationSource source = new UrlBasedCorsConfigurationSource();
        source.registerCorsConfiguration("/**", config); return source;
    }
    @Bean public PasswordEncoder passwordEncoder() { return new BCryptPasswordEncoder(); }
}
EOF

cat << 'EOF' > backend-mercado/src/main/java/com/mercadosmart/backend/controller/AuthController.java
package com.mercadosmart.backend.controller;
import com.mercadosmart.backend.model.Distribuidora;
import com.mercadosmart.backend.repository.DistribuidoraRepository;
import com.mercadosmart.backend.security.JwtService;
import org.springframework.beans.factory.annotation.Autowired; import org.springframework.http.ResponseEntity;
import org.springframework.security.crypto.password.PasswordEncoder; import org.springframework.web.bind.annotation.*;
import java.util.Collections; import java.util.Map;
@RestController @RequestMapping("/api/auth")
public class AuthController {
    @Autowired private DistribuidoraRepository repository;
    @Autowired private PasswordEncoder passwordEncoder;
    @Autowired private JwtService jwtService;
    @PostMapping("/register")
    public ResponseEntity<?> register(@RequestBody Distribuidora request) {
        if (repository.findByEmail(request.getEmail()).isPresent()) return ResponseEntity.badRequest().body("E-mail já cadastrado.");
        request.setSenha(passwordEncoder.encode(request.getSenha())); repository.save(request);
        return ResponseEntity.ok("Distribuidora cadastrada com sucesso!");
    }
    @PostMapping("/login")
    public ResponseEntity<?> login(@RequestBody Map<String, String> request) {
        Distribuidora distribuidora = repository.findByEmail(request.get("email")).orElse(null);
        if (distribuidora == null || !passwordEncoder.matches(request.get("senha"), distribuidora.getSenha())) return ResponseEntity.status(401).body("Credenciais inválidas.");
        return ResponseEntity.ok(Collections.singletonMap("token", jwtService.gerarToken(distribuidora)));
    }
}
EOF

cat << 'EOF' > backend-mercado/src/main/java/com/mercadosmart/backend/controller/ProdutoController.java
package com.mercadosmart.backend.controller;
import com.mercadosmart.backend.model.Distribuidora; import com.mercadosmart.backend.model.Produto;
import com.mercadosmart.backend.repository.ProdutoRepository;
import org.springframework.beans.factory.annotation.Autowired; import org.springframework.http.ResponseEntity;
import org.springframework.security.core.context.SecurityContextHolder; import org.springframework.web.bind.annotation.*;
import java.util.List;
@RestController @RequestMapping("/api/produtos")
public class ProdutoController {
    @Autowired private ProdutoRepository produtoRepository;
    @GetMapping
    public ResponseEntity<List<Produto>> listarMeusProdutos() {
        Distribuidora logada = (Distribuidora) SecurityContextHolder.getContext().getAuthentication().getPrincipal();
        return ResponseEntity.ok(produtoRepository.findByDistribuidora(logada));
    }
}
EOF

echo "✅ Estrutura do Backend criada com sucesso!"
