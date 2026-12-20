package com.steamkit.shared.steam.dto;

import java.util.List;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;

/**
 * Respuesta de https://store.steampowered.com/api/storesearch/.
 * Los campos numericos van boxed para tolerar omisiones de Steam (Jackson 3).
 */
@JsonIgnoreProperties(ignoreUnknown = true)
public record StoreSearchResponse(Integer total, List<Item> items) {

	@JsonIgnoreProperties(ignoreUnknown = true)
	public record Item(
			Long id,
			String name,
			String type,
			String tiny_image
	) {
	}
}
