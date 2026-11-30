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
