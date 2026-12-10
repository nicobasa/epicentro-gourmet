package com.epicentrogourmet.test.security;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.core.annotation.Order;
import org.springframework.http.HttpMethod;
import org.springframework.http.MediaType;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.web.SecurityFilterChain;

import jakarta.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.nio.charset.StandardCharsets;

@Configuration
public class SecurityConfig {

    @Bean
    public PasswordEncoder passwordEncoder() {
        return new BCryptPasswordEncoder();
    }

    /**
     * Cadena exclusiva de la API REST (/api/**).
     * Los GET son públicos; los POST requieren usuario (HTTP Basic desde el botón "Authorize" de Swagger,
     * o la sesión iniciada en la página web). Los errores de seguridad se responden en JSON.
     */
    @Bean
    @Order(1)
    public SecurityFilterChain apiSecurityFilterChain(HttpSecurity http, CustomUserDetailsService userDetailsService) throws Exception {
        http
                .securityMatcher("/api/**")
                .userDetailsService(userDetailsService)
                .csrf(csrf -> csrf.disable())
                .authorizeHttpRequests(auth -> auth
                        .requestMatchers(HttpMethod.GET, "/api/**").permitAll()
                        .requestMatchers(HttpMethod.POST, "/api/festivales/**", "/api/unidades/**").hasRole("ADMIN")
                        .requestMatchers(HttpMethod.POST, "/api/platos/**").hasAnyRole("RESPONSABLE", "ADMIN")
                        .requestMatchers(HttpMethod.POST, "/api/pedidos/**").hasAnyRole("CAJERO", "RESPONSABLE", "ADMIN")
                        .anyRequest().authenticated()
                )
                .httpBasic(basic -> basic.authenticationEntryPoint((request, response, ex) ->
                        escribirJson(response, HttpServletResponse.SC_UNAUTHORIZED,
                                "Se requiere iniciar sesión. En Swagger usá el botón Authorize con usuario y contraseña.")))
                .exceptionHandling(ex -> ex
                        .authenticationEntryPoint((request, response, e) ->
                                escribirJson(response, HttpServletResponse.SC_UNAUTHORIZED,
                                        "Se requiere iniciar sesión. En Swagger usá el botón Authorize con usuario y contraseña."))
                        .accessDeniedHandler((request, response, e) ->
                                escribirJson(response, HttpServletResponse.SC_FORBIDDEN,
                                        "El usuario no tiene permiso para usar este endpoint.")));
        return http.build();
    }

    @Bean
    @Order(2)
    public SecurityFilterChain securityFilterChain(HttpSecurity http, CustomUserDetailsService userDetailsService) throws Exception {

        http
                .userDetailsService(userDetailsService)
                .authorizeHttpRequests(auth -> auth
                        .requestMatchers(
                                "/",
                                "/login",
                                "/registro-unidad",
                                "/css/**",
                                "/swagger-ui/**",
                                "/v3/api-docs/**",
                                "/swagger-ui.html"
                        ).permitAll()
                        .requestMatchers("/admin/**").hasRole("ADMIN")
                        .requestMatchers("/responsable/**").hasAnyRole("RESPONSABLE", "ADMIN")
                        .requestMatchers("/empleado/**", "/recibos/**").hasAnyRole("EMPLEADO", "CAJERO", "ADMIN")
                        .requestMatchers("/caja/**").hasRole("CAJERO")
                        .requestMatchers("/pedidos/**").hasAnyRole("ADMIN", "RESPONSABLE", "CAJERO")
                        .anyRequest().authenticated()
                )
                .formLogin(form -> form
                        .loginPage("/login")
                        .defaultSuccessUrl("/", true)
                        .permitAll()
                )
                .logout(logout -> logout
                        .logoutSuccessUrl("/login?logout")
                        .permitAll()
                );

        return http.build();
    }

    private static void escribirJson(HttpServletResponse response, int status, String mensaje) throws IOException {
        response.setStatus(status);
        response.setCharacterEncoding(StandardCharsets.UTF_8.name());
        response.setContentType(MediaType.APPLICATION_JSON_VALUE);
        response.getWriter().write("{\"status\":" + status + ",\"error\":\"" + mensaje.replace("\"", "'") + "\"}");
    }
}
