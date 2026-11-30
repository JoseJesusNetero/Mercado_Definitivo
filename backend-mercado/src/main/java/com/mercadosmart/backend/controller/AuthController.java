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
