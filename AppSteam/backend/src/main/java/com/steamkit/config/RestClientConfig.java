package com.steamkit.config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.http.client.SimpleClientHttpRequestFactory;
import org.springframework.web.client.RestClient;

/**
 * Unico cliente HTTP hacia la Steam Web API. Solo el backend habla con Steam
 * (ver CONTEXTO.md §8.3): el frontend nunca llama a Steam directamente.
 */
@Configuration
public class RestClientConfig {

	private static final int CONNECT_TIMEOUT_MS = 5_000;
	private static final int READ_TIMEOUT_MS = 10_000;

	@Bean
	RestClient steamRestClient(SteamProperties properties) {
		SimpleClientHttpRequestFactory factory = new SimpleClientHttpRequestFactory();
		factory.setConnectTimeout(CONNECT_TIMEOUT_MS);
		factory.setReadTimeout(READ_TIMEOUT_MS);

		return RestClient.builder()
				.baseUrl(properties.apiBaseUrl())
				.requestFactory(factory)
				.build();
	}
}
