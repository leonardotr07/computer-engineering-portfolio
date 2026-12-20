package com.steamkit.gamesearch;

import java.nio.charset.StandardCharsets;

import com.github.tomakehurst.wiremock.WireMockServer;
import com.github.tomakehurst.wiremock.client.WireMock;
import com.github.tomakehurst.wiremock.core.WireMockConfiguration;
import org.junit.jupiter.api.AfterAll;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.DynamicPropertyRegistry;
import org.springframework.test.context.DynamicPropertySource;
import org.springframework.test.web.servlet.MockMvc;
import org.springframework.test.web.servlet.setup.MockMvcBuilders;
import org.springframework.web.context.WebApplicationContext;

import static com.github.tomakehurst.wiremock.client.WireMock.aResponse;
import static com.github.tomakehurst.wiremock.client.WireMock.equalTo;
import static com.github.tomakehurst.wiremock.client.WireMock.getRequestedFor;
import static com.github.tomakehurst.wiremock.client.WireMock.urlPathEqualTo;
import static org.springframework.test.web.servlet.request.MockMvcRequestBuilders.get;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.jsonPath;
import static org.springframework.test.web.servlet.result.MockMvcResultMatchers.status;

/**
 * Prueba de integracion de GET /api/v1/games/search:
 * Controller -> Service -> CachedGameSearch -> HttpSteamClient -> WireMock.
 */
@SpringBootTest
class GameSearchIntegrationTest {

	private static final String STORE_SEARCH_PATH = "/store/storesearch/";

	private static final WireMockServer SERVER = new WireMockServer(WireMockConfiguration.options().dynamicPort());

	static {
		SERVER.start();
	}

	@DynamicPropertySource
	static void steamProperties(DynamicPropertyRegistry registry) {
		registry.add("steam.api-base-url", () -> "http://localhost:" + SERVER.port());
		registry.add("steam.store-api-base-url", () -> "http://localhost:" + SERVER.port() + "/store");
		registry.add("steam.api-key", () -> "test-key");
	}

	@AfterAll
	static void stopServer() {
		SERVER.stop();
	}

	@Autowired
	private WebApplicationContext context;

	private MockMvc mockMvc;

	@BeforeEach
	void setUp() {
		SERVER.resetAll();
		mockMvc = MockMvcBuilders.webAppContextSetup(context).build();
	}

	@Test
	void buscaJuegosYFiltraLosQueNoSonApps() throws Exception {
		SERVER.stubFor(WireMock.get(urlPathEqualTo(STORE_SEARCH_PATH))
				.withQueryParam("term", equalTo("left 4 dead 2"))
				.withQueryParam("cc", equalTo("US"))
				.withQueryParam("l", equalTo("english"))
				.willReturn(aResponse().withStatus(200)
						.withHeader("Content-Type", "application/json")
						.withBody(fixture("steam-store-search-l4d2.json"))));

		mockMvc.perform(get("/api/v1/games/search").param("q", "Left 4 Dead 2"))
				.andExpect(status().isOk())
				.andExpect(jsonPath("$.query").value("Left 4 Dead 2"))
				.andExpect(jsonPath("$.results.length()").value(2))
				.andExpect(jsonPath("$.results[0].appId").value(550))
				.andExpect(jsonPath("$.results[0].name").value("Left 4 Dead 2"))
				.andExpect(jsonPath("$.results[0].imageUrl").isNotEmpty())
				.andExpect(jsonPath("$.results[1].appId").value(1174581))
				.andExpect(jsonPath("$.results[1].imageUrl").isNotEmpty());
	}

	@Test
	void queryVaciaOCortaDevuelve400() throws Exception {
		mockMvc.perform(get("/api/v1/games/search"))
				.andExpect(status().isBadRequest())
				.andExpect(jsonPath("$.error").value("bad_request"));

		mockMvc.perform(get("/api/v1/games/search").param("q", "a"))
				.andExpect(status().isBadRequest())
				.andExpect(jsonPath("$.error").value("bad_request"));

		mockMvc.perform(get("/api/v1/games/search").param("q", "x".repeat(81)))
				.andExpect(status().isBadRequest())
				.andExpect(jsonPath("$.error").value("bad_request"));
	}

	@Test
	void errorDeSteamDevuelve502() throws Exception {
		SERVER.stubFor(WireMock.get(urlPathEqualTo(STORE_SEARCH_PATH))
				.withQueryParam("term", equalTo("fallo"))
				.willReturn(aResponse().withStatus(500)));

		mockMvc.perform(get("/api/v1/games/search").param("q", "fallo"))
				.andExpect(status().isBadGateway())
				.andExpect(jsonPath("$.error").value("steam_unavailable"));
	}

	@Test
	void cacheEvitaSegundaBusquedaEnSteam() throws Exception {
		SERVER.stubFor(WireMock.get(urlPathEqualTo(STORE_SEARCH_PATH))
				.withQueryParam("term", equalTo("cache game"))
				.willReturn(aResponse().withStatus(200)
						.withHeader("Content-Type", "application/json")
						.withBody(fixture("steam-store-search-l4d2.json"))));

		for (int i = 0; i < 2; i++) {
			mockMvc.perform(get("/api/v1/games/search").param("q", "Cache Game"))
					.andExpect(status().isOk())
					.andExpect(jsonPath("$.results.length()").value(2));
		}

		SERVER.verify(1, getRequestedFor(urlPathEqualTo(STORE_SEARCH_PATH))
				.withQueryParam("term", equalTo("cache game")));
	}

	private static String fixture(String name) {
		try (var in = GameSearchIntegrationTest.class.getResourceAsStream("/fixtures/" + name)) {
			if (in == null) {
				throw new IllegalStateException("No existe el fixture " + name);
			}
			return new String(in.readAllBytes(), StandardCharsets.UTF_8);
		} catch (java.io.IOException ex) {
			throw new IllegalStateException("No se pudo leer el fixture " + name, ex);
		}
	}
}
