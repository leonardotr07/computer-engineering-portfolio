package com.steamkit.shared.steam.dto;

import java.util.List;

import com.fasterxml.jackson.annotation.JsonIgnoreProperties;

/**
 * Respuesta de ISteamNews/GetNewsForApp/v0002.
 * Tolerante a campos ausentes o desconocidos (schema drift).
 */
@JsonIgnoreProperties(ignoreUnknown = true)
public record NewsForAppResponse(AppNews appnews) {

	@JsonIgnoreProperties(ignoreUnknown = true)
	public record AppNews(long appid, List<NewsItem> newsitems) {
	}

	@JsonIgnoreProperties(ignoreUnknown = true)
	public record NewsItem(
			String gid,
			String title,
			String url,
			String author,
			String contents,
			String feedlabel,
			long date
	) {
	}
}
