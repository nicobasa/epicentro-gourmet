package com.epicentrogourmet.test.config;

import io.swagger.v3.oas.models.Components;
import io.swagger.v3.oas.models.OpenAPI;
import io.swagger.v3.oas.models.info.Info;
import io.swagger.v3.oas.models.security.SecurityScheme;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

/** Documentación Swagger / OpenAPI de la API REST (Hito 3). UI: /swagger-ui.html */
@Configuration
public class OpenApiConfig {

    public static final String BASIC_AUTH = "basicAuth";

    @Bean
    OpenAPI epicentroGourmetOpenApi() {
        return new OpenAPI()
                .info(new Info()
                        .title("Epicentro Gourmet - API REST")
                        .version("Hito 3")
                        .description("""
                                API REST del Grupo 5 (Orientación a Objetos II).
                                Los GET son públicos. Los POST requieren usuario: presionar **Authorize** \
                                e ingresar usuario y contraseña de una cuenta con el rol indicado en cada endpoint."""))
                .components(new Components().addSecuritySchemes(BASIC_AUTH,
                        new SecurityScheme().type(SecurityScheme.Type.HTTP).scheme("basic")
                                .description("Usuario y contraseña de la aplicación.")));
    }
}
