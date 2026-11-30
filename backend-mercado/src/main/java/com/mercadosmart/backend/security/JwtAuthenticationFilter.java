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
