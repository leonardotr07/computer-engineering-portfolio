package com.steamkit.patchnews;

import org.springframework.boot.context.properties.ConfigurationProperties;

/**
 * Limites y valores por defecto de la idea 17 (Resumen de parches).
 */
@ConfigurationProperties(prefix = "patchnews")
public record PatchNewsProperties(
		int maxAppIds,
		int maxLibraryGames,
		int newsCountPerApp,
		int maxPatchesPerGame,
		int defaultDays,
		int maxDays,
		int parallelism
) {
}
