package com.mercadosmart.backend.repository;
import com.mercadosmart.backend.model.Produto;
import com.mercadosmart.backend.model.Distribuidora;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
public interface ProdutoRepository extends JpaRepository<Produto, Long> { List<Produto> findByDistribuidora(Distribuidora distribuidora); }
