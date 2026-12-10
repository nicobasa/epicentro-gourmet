package com.epicentrogourmet.test;

import com.epicentrogourmet.test.dto.LiquidacionHaberDTO;
import com.epicentrogourmet.test.entity.*;
import com.epicentrogourmet.test.repository.*;
import com.epicentrogourmet.test.service.ReporteService;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.boot.webmvc.test.autoconfigure.AutoConfigureMockMvc;
import org.springframework.http.MediaType;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.security.test.context.support.WithMockUser;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.transaction.annotation.Transactional;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.List;
import java.util.concurrent.atomic.AtomicInteger;

import static org.hamcrest.Matchers.*;
import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertTrue;
import static org.springframework.security.test.web.servlet.request.SecurityMockMvcRequestPostProcessors.httpBasic;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.post;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.*;

/** Correcciones del Hito 2 (liquidación de haberes, pedidos del día) y API REST del Hito 3. */
@SpringBootTest
@AutoConfigureMockMvc
@Transactional
class Hito3Test {
    @Autowired MockMvc mvc;
    @Autowired ReporteService reportes;
    @Autowired FestivalRepository festivales;
    @Autowired UnidadVentaRepository unidades;
    @Autowired EmpleadoRepository empleados;
    @Autowired AsignacionLaboralRepository asignaciones;
    @Autowired UsuarioRepository usuarios;
    @Autowired RolRepository roles;
    @Autowired PasswordEncoder encoder;

    static final AtomicInteger secuencia = new AtomicInteger(500);
    LocalDate hoy = LocalDate.now();
    Festival enCurso;
    Festival terminado;
    FoodTruck unidad;

    @BeforeEach
    void preparar() {
        enCurso = festival("Festival en curso", hoy.minusDays(5), hoy.plusDays(20));   // 26 días
        terminado = festival("Festival terminado", hoy.minusDays(60), hoy.minusDays(50));
        unidad = new FoodTruck();
        unidad.setNombreComercial("Truck Hito 3");
        unidad.setCodigo("HT" + String.format("%08d", secuencia.incrementAndGet()));
        unidad.setSuperficie(10.0);
        unidad.setPatente("AB123CD");
        unidades.save(unidad);
        for (Festival f : List.of(enCurso, terminado)) {
            f.getUnidadesDeVenta().add(unidad);
            festivales.save(f);
            unidad.getFestivales().add(f);
        }
    }

    @Test
    void liquidacionDeHaberesDesglosaRolDiasYTotal() {
        Cajero cajero = new Cajero();
        completar(cajero, "Caja", enCurso.getFechaInicio().minusYears(3));
        cajero.setTurno("Mañana");
        empleados.save(cajero);
        Cocinero cocinero = new Cocinero();
        completar(cocinero, "Cocina", LocalDate.of(2015, 1, 1));
        cocinero.setCategoria(CategoriaCocina.COCINERO);
        empleados.save(cocinero);
        asignar(cajero);
        asignar(cocinero);

        List<LiquidacionHaberDTO> liquidacion = reportes.liquidacionHaberes(unidad.getId(), enCurso.getId());

        assertEquals(2, liquidacion.size());
        LiquidacionHaberDTO caja = liquidacion.stream().filter(l -> l.rol().equals("Cajero")).findFirst().orElseThrow();
        assertEquals(26, caja.diasTrabajados());
        assertEquals(new BigDecimal("100"), caja.porcentaje());
        assertEquals(new BigDecimal("15000.00"), caja.adicional());          // 3 años x 5.000
        assertEquals(new BigDecimal("115000.00"), caja.total());
        assertTrue(caja.conceptoAdicional().startsWith("Antigüedad"));
        LiquidacionHaberDTO cocina = liquidacion.stream().filter(l -> l.rol().equals("Cocinero")).findFirst().orElseThrow();
        assertEquals(new BigDecimal("150000.00"), cocina.adicional());
        assertEquals(new BigDecimal("250000.00"), cocina.total());
    }

    @Test
    @WithMockUser(roles = "ADMIN")
    void panelDelResponsableMuestraLaLiquidacionDeHaberes() throws Exception {
        Cocinero lavaplatos = new Cocinero();
        completar(lavaplatos, "Lava", LocalDate.of(2020, 1, 1));
        lavaplatos.setCategoria(CategoriaCocina.LAVAPLATOS);
        empleados.save(lavaplatos);
        asignar(lavaplatos);
        mvc.perform(get("/responsable/panel").param("unidadId", unidad.getId().toString())
                        .param("festivalId", enCurso.getId().toString()))
                .andExpect(status().isOk())
                .andExpect(content().string(containsString("Liquidación de haberes")))
                .andExpect(content().string(containsString("Total de haberes del festival")));
    }

    @Test
    @WithMockUser(roles = "ADMIN")
    void altaDePedidoSoloOfreceFestivalesEnCursoYConsultaPorDia() throws Exception {
        mvc.perform(get("/pedidos/nuevo"))
                .andExpect(status().isOk())
                .andExpect(model().attribute("fechaConsulta", hoy))
                .andExpect(model().attribute("festivales", hasItem(hasProperty("nombre", is("Festival en curso")))))
                .andExpect(model().attribute("festivales", not(hasItem(hasProperty("nombre", is("Festival terminado"))))));
    }

    @Test
    @WithMockUser(roles = "ADMIN")
    void consultaDePedidosRechazaFechasFuturas() throws Exception {
        mvc.perform(get("/pedidos/nuevo").param("fecha", hoy.plusDays(1).toString()))
                .andExpect(status().isOk())
                .andExpect(model().attribute("fechaConsulta", hoy))
                .andExpect(model().attributeExists("error"));
    }

    @Test
    void getDeLaApiEsPublicoYDevuelveJson() throws Exception {
        mvc.perform(get("/api/festivales/buscar").param("nombre", "en curso").param("temporada", "Test")
                        .param("desde", hoy.minusYears(1).toString()).param("hasta", hoy.plusYears(1).toString()))
                .andExpect(status().isOk())
                .andExpect(content().contentTypeCompatibleWith(MediaType.APPLICATION_JSON))
                .andExpect(jsonPath("$[0].nombre").value("Festival en curso"));
    }

    @Test
    void erroresDeLaApiSeRespondenEnJson() throws Exception {
        mvc.perform(get("/api/festivales/buscar").param("nombre", "x").param("temporada", "Test")
                        .param("desde", "2026-12-31").param("hasta", "2026-01-01"))
                .andExpect(status().isBadRequest())
                .andExpect(content().contentTypeCompatibleWith(MediaType.APPLICATION_JSON))
                .andExpect(jsonPath("$.error").value(containsString("fecha inicial")));
        mvc.perform(get("/api/platos/buscar").param("unidadId", "1"))
                .andExpect(status().isBadRequest())
                .andExpect(jsonPath("$.error").value(containsString("nombre")));
    }

    @Test
    void postDeLaApiSinUsuarioDevuelve401EnJson() throws Exception {
        mvc.perform(post("/api/pedidos").contentType(MediaType.APPLICATION_JSON)
                        .content("{\"festivalId\":1,\"unidadVentaId\":1,\"plato1Id\":1,\"cantidad1\":1}"))
                .andExpect(status().isUnauthorized())
                .andExpect(jsonPath("$.status").value(401));
    }

    @Test
    @WithMockUser(roles = "EMPLEADO")
    void postDeFestivalConEmpleadoDevuelve403() throws Exception {
        mvc.perform(post("/api/festivales").contentType(MediaType.APPLICATION_JSON).content("{}"))
                .andExpect(status().isForbidden())
                .andExpect(jsonPath("$.status").value(403));
    }

    @Test
    void postDeFestivalConAdministradorPorHttpBasic() throws Exception {
        Usuario admin = new Usuario();
        admin.setUsername("admin-api-test");
        admin.setPassword(encoder.encode("clave-test"));
        admin.setRol(roles.findByNombre("ADMIN").orElseThrow());
        usuarios.save(admin);
        String body = """
                {"nombre":"Festival API","temporada":"Invierno","fechaInicio":"2027-07-01","fechaFin":"2027-07-10",
                 "costoPorSuperficie":500,"costoPorMontaje":10,"plusElectricidad":2000,"sueldoBase":100000,
                 "montoAnioAntiguedad":5000,"plusCocinero":150000,"plusCocineroAyudante":100000,"plusLavaplatos":50000}
                """;
        mvc.perform(post("/api/festivales").with(httpBasic("admin-api-test", "clave-test"))
                        .contentType(MediaType.APPLICATION_JSON).content(body))
                .andExpect(status().isCreated())
                .andExpect(jsonPath("$.nombre").value("Festival API"));
    }

    @Test
    void swaggerDocumentaLosOchoEndpoints() throws Exception {
        mvc.perform(get("/v3/api-docs"))
                .andExpect(status().isOk())
                .andExpect(jsonPath("$.components.securitySchemes.basicAuth.scheme").value("basic"))
                .andExpect(jsonPath("$.paths['/api/festivales/buscar'].get").exists())
                .andExpect(jsonPath("$.paths['/api/festivales'].post").exists())
                .andExpect(jsonPath("$.paths['/api/pedidos/buscar'].get").exists())
                .andExpect(jsonPath("$.paths['/api/pedidos'].post").exists())
                .andExpect(jsonPath("$.paths['/api/platos/buscar'].get").exists())
                .andExpect(jsonPath("$.paths['/api/platos'].post").exists())
                .andExpect(jsonPath("$.paths['/api/unidades/buscar'].get").exists())
                .andExpect(jsonPath("$.paths['/api/unidades/vincular'].post").exists());
        mvc.perform(get("/swagger-ui/index.html")).andExpect(status().isOk());
    }

    private Festival festival(String nombre, LocalDate inicio, LocalDate fin) {
        Festival festival = new Festival();
        festival.setNombre(nombre);
        festival.setTemporada("Test");
        festival.setFechaInicio(inicio);
        festival.setFechaFin(fin);
        festival.setCosto(Costo.valoresPredeterminados());
        return festivales.save(festival);
    }

    private void completar(Empleado empleado, String nombre, LocalDate ingreso) {
        empleado.setNombre(nombre);
        empleado.setApellido("Hito3");
        empleado.setDni(70000000L + secuencia.incrementAndGet());
        empleado.setFechaNacimiento(LocalDate.of(1990, 1, 1));
        empleado.setFechaIngreso(ingreso);
        empleado.setSueldoBase(100000.0);
        empleado.setActivo(true);
        empleado.setUnidadVenta(unidad);
        Usuario cuenta = new Usuario();
        cuenta.setUsername(nombre.toLowerCase() + secuencia.incrementAndGet() + "@hito3.test");
        cuenta.setPassword(encoder.encode("test-only"));
        cuenta.setRol(roles.findByNombre("EMPLEADO").orElseThrow());
        usuarios.save(cuenta);
        empleado.setUsuario(cuenta);
    }

    private void asignar(Empleado empleado) {
        AsignacionLaboral asignacion = new AsignacionLaboral();
        asignacion.setEmpleado(empleado);
        asignacion.setFestival(enCurso);
        asignacion.setUnidad(unidad);
        asignacion.setFechaInicio(enCurso.getFechaInicio());
        asignacion.setFechaFin(enCurso.getFechaFin());
        asignaciones.save(asignacion);
    }
}
