package com.steamkit.shared.web;

import java.time.Instant;

import org.springframework.beans.factory.annotation.Value;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

/**
 * Endpoint minimo para comprobar que el backend esta vivo y que el proxy
 * de Vite (/api -> :8080) funciona.
 */
@RestController
@RequestMapping("/api/v1")
public class PingController {

	private final String appName;

	public PingController(@Value("${spring.application.name}") String appName) {
		this.appName = appName;
	}

	@GetMapping("/ping")
	public PingResponse ping() {
		return new PingResponse("ok", appName, Instant.now().toString());
	}

	public record PingResponse(String status, String app, String time) {
	}
}
