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
