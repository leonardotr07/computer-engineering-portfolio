package com.steamkit.patchnews;

import java.util.ArrayList;
import java.util.List;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

import com.steamkit.patchnews.PatchNewsModels.PatchesResponse;

/**
 * GET /api/v1/patches?appIds=730,570&days=30
 * GET /api/v1/patches?steamId=76561197960287930&days=30
 *
 * Exactamente uno de appIds o steamId. days es opcional (por defecto 30, max 90).
 */
@RestController
@RequestMapping("/api/v1/patches")
public class PatchNewsController {

	private final PatchNewsService service;

	public PatchNewsController(PatchNewsService service) {
		this.service = service;
	}

	@GetMapping
	public PatchesResponse patches(
			@RequestParam(name = "appIds", required = false) String appIds,
			@RequestParam(name = "steamId", required = false) String steamId,
			@RequestParam(name = "days", required = false) Integer days) {

		boolean hasAppIds = appIds != null && !appIds.isBlank();
		boolean hasSteamId = steamId != null && !steamId.isBlank();
		if (hasAppIds == hasSteamId) {
			throw new IllegalArgumentException("Debes indicar appIds o steamId (y solo uno)");
		}
		if (hasSteamId) {
			String trimmed = steamId.trim();
			if (!trimmed.matches("\\d{17}")) {
				throw new IllegalArgumentException("steamId debe ser un SteamID64 numerico de 17 digitos");
			}
			return service.getPatchesBySteamId(Long.parseLong(trimmed), days);
		}
		return service.getPatchesByAppIds(parseAppIds(appIds), days);
	}

	private static List<Long> parseAppIds(String raw) {
		List<Long> result = new ArrayList<>();
		for (String token : raw.split(",")) {
			String trimmed = token.trim();
			if (trimmed.isEmpty()) {
				continue;
			}
			if (!trimmed.matches("\\d{1,15}")) {
				throw new IllegalArgumentException(
						"appIds debe ser una lista de App IDs numericos separados por comas");
			}
			result.add(Long.parseLong(trimmed));
		}
		if (result.isEmpty()) {
			throw new IllegalArgumentException(
					"appIds debe ser una lista de App IDs numericos separados por comas");
		}
		return result;
	}
}
