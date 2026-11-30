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
