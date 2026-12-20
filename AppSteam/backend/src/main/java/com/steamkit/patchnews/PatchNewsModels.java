package com.steamkit.patchnews;

import java.time.Instant;
import java.util.List;

/**
 * Modelos de respuesta de GET /api/v1/patches (idea 17).
 */
public final class PatchNewsModels {

	private PatchNewsModels() {
	}

	public record PatchesResponse(
			String attribution,
			Instant generatedAt,
			int days,
			List<GamePatches> games,
			String note
	) {
	}

	/**
	 * @param name         nombre del juego si se conoce (modo steamId); null en modo appIds
	 * @param note         aviso cuando no se pudieron obtener noticias de ese juego; null si fue bien
	 * @param familyShared true si Steam lo devuelve como prestado (biblioteca familiar)
	 */
	public record GamePatches(
			long appId,
			String name,
			List<PatchItem> patches,
			String note,
			boolean familyShared
	) {
	}

	/**
	 * @param automatic siempre true en el MVP: resumen heuristico sin LLM
	 */
	public record PatchItem(
			String gid,
			String title,
			String url,
			Instant publishedAt,
			String summary,
			boolean truncated,
			boolean automatic
	) {
	}
}
