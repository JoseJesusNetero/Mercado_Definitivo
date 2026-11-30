package com.mercadosmart.backend.security;

import com.mercadosmart.backend.model.Distribuidora;
import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.util.Date;

@Service
public class JwtService {

    @Value("${jwt.secret}")
    private String secretKey;

    @Value("${jwt.expiration}")
    private long jwtExpiration;

    // Gera o Token JWT
    public String gerarToken(Distribuidora distribuidora) {
        return Jwts.builder()
                .subject(distribuidora.getEmail()) // Novo método (antigo setSubject)
                .claim("nome", distribuidora.getNome())
                .issuedAt(new Date()) // Novo método (antigo setIssuedAt)
                .expiration(new Date(System.currentTimeMillis() + jwtExpiration)) // Novo método (antigo setExpiration)
                .signWith(Keys.hmacShaKeyFor(secretKey.getBytes()))
                .compact();
    }

    // Extrai o e-mail (Subject) de dentro do Token
    public String extrairEmail(String token) {
        return Jwts.parser() // 👈 AQUI ESTÁ A CORREÇÃO (era parserBuilder)
                .verifyWith(Keys.hmacShaKeyFor(secretKey.getBytes())) // Novo método (antigo setSigningKey)
                .build()
                .parseSignedClaims(token) // Novo método (antigo parseClaimsJws)
                .getPayload() // Novo método (antigo getBody)
                .getSubject();
    }

    // Valida se o Token é verdadeiro e não expirou
    public boolean validarToken(String token) {
        try {
            Jwts.parser()
                    .verifyWith(Keys.hmacShaKeyFor(secretKey.getBytes()))
                    .build()
                    .parseSignedClaims(token);
            return true;
        } catch (Exception e) {
            return false;
        }
    }
}
