package com.mercadosmart.backend.repository;
import com.mercadosmart.backend.model.Distribuidora;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.Optional;
public interface DistribuidoraRepository extends JpaRepository<Distribuidora, Long> { Optional<Distribuidora> findByEmail(String email); }
