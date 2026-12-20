package com.steamkit.patchnews;

import java.time.Clock;
import java.time.Instant;
import java.time.temporal.ChronoUnit;
import java.util.ArrayList;
import java.util.Comparator;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.concurrent.CopyOnWriteArrayList;
import java.util.function.Function;
import java.util.stream.Collectors;
import java.util.concurrent.ExecutionException;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.Future;
import java.util.concurrent.Semaphore;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import com.steamkit.patchnews.PatchNewsModels.GamePatches;
import com.steamkit.patchnews.PatchNewsModels.PatchItem;
import com.steamkit.patchnews.PatchNewsModels.PatchesResponse;
import com.steamkit.shared.steam.SteamApiException;
import com.steamkit.shared.steam.SteamClient;
import com.steamkit.shared.steam.dto.NewsForAppResponse.NewsItem;
import com.steamkit.shared.steam.dto.OwnedGamesResponse;
import com.steamkit.shared.steam.dto.RecentlyPlayedGamesResponse;

/**
 * Logica de la idea 17: obtener notas de parche recientes de uno o varios
 * juegos, limpiarlas y resumirlas.
 */
@Service
public class PatchNewsService {

	private static final Logger log = LoggerFactory.getLogger(PatchNewsService.class);

	static final String ATTRIBUTION = "Datos de Steam";
	static final String STEAM_NEWS_URL = "https://store.steampowered.com/news/app/";
	static final String PARTIAL_ERROR_NOTE = "No se pudieron obtener noticias de Steam para este juego";
	static final String RECENT_ORDER_NOTE = "Steam no expone la fecha exacta de ultimo jugado para otras cuentas; el orden se aproxima con la actividad de las ultimas 2 semanas";
	static final String NO_RECENT_ACTIVITY_NOTE = "Steam no expone actividad reciente para esta cuenta. Revisa en Steam que los detalles del juego y el tiempo de juego sean publicos";
	static final int RECENT_GAMES_COUNT_ALL = 0;

	private final SteamClient steamClient;
	private final CachedNewsFetcher cachedNewsFetcher;
	private final NewsSummarizer summarizer;
	private final PatchNewsProperties properties;
	private final Clock clock;

	@Autowired
	public PatchNewsService(SteamClient steamClient, CachedNewsFetcher cachedNewsFetcher,
			NewsSummarizer summarizer, PatchNewsProperties properties) {
		this(steamClient, cachedNewsFetcher, summarizer, properties, Clock.systemUTC());
	}

	PatchNewsService(SteamClient steamClient, CachedNewsFetcher cachedNewsFetcher,
			NewsSummarizer summarizer, PatchNewsProperties properties, Clock clock) {
		this.steamClient = steamClient;
		this.cachedNewsFetcher = cachedNewsFetcher;
		this.summarizer = summarizer;
		this.properties = properties;
		this.clock = clock;
	}

	public PatchesResponse getPatchesByAppIds(List<Long> appIds, Integer days) {
		if (appIds == null || appIds.isEmpty()) {
			throw new IllegalArgumentException("Debes indicar al menos un App ID");
		}
		if (appIds.size() > properties.maxAppIds()) {
			throw new IllegalArgumentException(
					"Se admiten como maximo " + properties.maxAppIds() + " App IDs por peticion");
		}
		for (Long appId : appIds) {
			if (appId == null || appId <= 0) {
				throw new IllegalArgumentException("Los App IDs deben ser numeros positivos");
			}
		}
		List<Target> targets = appIds.stream().map(appId -> new Target(appId, null, false)).toList();
		return fetchPatches(targets, days, true, null);
	}

	public PatchesResponse getPatchesBySteamId(long steamId, Integer days) {
		OwnedGamesResponse.Response library = steamClient.getOwnedGames(steamId);
		List<OwnedGamesResponse.Game> libraryGames = library.games().stream()
				.filter(game -> game.appid() != null)
				.toList();

		boolean hasLastPlayed = libraryGames.stream()
				.anyMatch(game -> game.rtime_last_played() != null && game.rtime_last_played() > 0);
		if (hasLastPlayed) {
			List<Target> targets = libraryGames.stream()
					.sorted(Comparator.comparingLong((OwnedGamesResponse.Game game) ->
							game.rtime_last_played() == null ? 0L : game.rtime_last_played()).reversed())
					.limit(properties.maxLibraryGames())
					.map(game -> new Target(game.appid(), game.name(),
							Boolean.TRUE.equals(game.family_shared())))
					.toList();
			// Se conserva el orden de biblioteca (ultimo jugado primero).
			return fetchPatches(targets, days, false, null);
		}

		// Otras cuentas no reciben rtime_last_played: se usa la actividad reciente
		// (ultimas 2 semanas) como aproximacion al orden de ultimo jugado.
		Map<Long, OwnedGamesResponse.Game> libraryByAppId = libraryGames.stream()
				.collect(Collectors.toMap(OwnedGamesResponse.Game::appid, Function.identity(),
						(first, second) -> first));
		RecentlyPlayedGamesResponse.Response recent =
				steamClient.getRecentlyPlayedGames(steamId, RECENT_GAMES_COUNT_ALL);
		List<RecentlyPlayedGamesResponse.Game> recentGames =
				recent == null || recent.games() == null ? List.of() : recent.games();
		if (recentGames.isEmpty()) {
			// Sin actividad reciente no se muestran juegos arbitrarios de la biblioteca.
			return fetchPatches(List.of(), days, false, NO_RECENT_ACTIVITY_NOTE);
		}
		Set<Long> seenAppIds = new HashSet<>();
		List<Target> targets = recentGames.stream()
				.filter(game -> game.appid() != null)
				.filter(game -> seenAppIds.add(game.appid()))
				.sorted(Comparator.comparingLong((RecentlyPlayedGamesResponse.Game game) ->
						game.playtime_2weeks() == null ? 0L : game.playtime_2weeks()).reversed())
				.limit(properties.maxLibraryGames())
				.map(game -> {
					OwnedGamesResponse.Game owned = libraryByAppId.get(game.appid());
					String name = game.name() != null && !game.name().isBlank()
							? game.name()
							: (owned != null ? owned.name() : null);
					boolean shared = owned != null && Boolean.TRUE.equals(owned.family_shared());
					return new Target(game.appid(), name, shared);
				})
				.toList();
		return fetchPatches(targets, days, false, RECENT_ORDER_NOTE);
	}

	private PatchesResponse fetchPatches(List<Target> targets, Integer requestedDays,
			boolean sortByLatestNews, String note) {
		int days = normalizeDays(requestedDays);
		Instant now = clock.instant();
		long cutoffEpochSeconds = now.minus(days, ChronoUnit.DAYS).getEpochSecond();

		List<GamePatches> games = fetchAll(targets, cutoffEpochSeconds);

		boolean allFailed = !games.isEmpty() && games.stream().allMatch(game -> game.note() != null);
		if (allFailed) {
			throw new SteamApiException("No se pudieron obtener noticias de Steam para ningun juego");
		}

		List<GamePatches> ordered = sortByLatestNews
				? games.stream()
						.sorted(Comparator.comparing(
								(GamePatches game) -> game.patches().isEmpty()
										? Instant.MIN
										: game.patches().getFirst().publishedAt())
								.reversed())
						.toList()
				: games;
		return new PatchesResponse(ATTRIBUTION, now.truncatedTo(ChronoUnit.SECONDS), days, ordered, note);
	}

	private List<GamePatches> fetchAll(List<Target> targets, long cutoffEpochSeconds) {
		if (targets.isEmpty()) {
			return List.of();
		}
		List<GamePatches> results = new CopyOnWriteArrayList<>();
		Semaphore semaphore = new Semaphore(Math.max(1, properties.parallelism()));
		try (ExecutorService executor = Executors.newVirtualThreadPerTaskExecutor()) {
			List<Future<GamePatches>> futures = new ArrayList<>();
			for (Target target : targets) {
				futures.add(executor.submit(() -> {
					semaphore.acquire();
					try {
						return fetchGame(target, cutoffEpochSeconds);
					} finally {
						semaphore.release();
					}
				}));
			}
			for (Future<GamePatches> future : futures) {
				try {
					results.add(future.get());
				} catch (InterruptedException ex) {
					Thread.currentThread().interrupt();
					throw new IllegalStateException("Peticion interrumpida", ex);
				} catch (ExecutionException ex) {
					Throwable cause = ex.getCause();
					if (cause instanceof RuntimeException runtime) {
						throw runtime;
					}
					throw new IllegalStateException("Error obteniendo noticias", cause);
				}
			}
		}
		// Conserva el orden de entrada (en modo steamId ya es el de ultimo jugado).
		List<GamePatches> ordered = new ArrayList<>();
		for (Target target : targets) {
			results.stream().filter(game -> game.appId() == target.appId()).findFirst().ifPresent(ordered::add);
		}
		return ordered;
	}

	private GamePatches fetchGame(Target target, long cutoffEpochSeconds) {
		try {
			List<NewsItem> news = cachedNewsFetcher.fetch(target.appId(), properties.newsCountPerApp());
			List<PatchItem> patches = news.stream()
					.filter(item -> item.title() != null && !item.title().isBlank())
					.filter(item -> item.date() >= cutoffEpochSeconds)
					.sorted(Comparator.comparingLong(NewsItem::date).reversed())
					.limit(properties.maxPatchesPerGame())
					.map(item -> toPatch(target.appId(), item))
					.toList();
			return new GamePatches(target.appId(), target.name(), patches, null,
					target.familyShared());
		} catch (SteamApiException ex) {
			log.warn("No se pudieron obtener noticias appId={}: {}", target.appId(), ex.getMessage());
			return new GamePatches(target.appId(), target.name(), List.of(), PARTIAL_ERROR_NOTE,
					target.familyShared());
		}
	}

	private PatchItem toPatch(long appId, NewsItem item) {
		NewsSummarizer.Summary summary = summarizer.summarize(item.contents());
		String summaryText = summary.text().isBlank()
				? NewsSummarizer.EMPTY_CONTENT_MESSAGE
				: summary.text();
		String url = (item.url() != null && !item.url().isBlank())
				? item.url()
				: STEAM_NEWS_URL + appId;
		return new PatchItem(
				item.gid(),
				item.title(),
				url,
				Instant.ofEpochSecond(item.date()),
				summaryText,
				summary.truncated(),
				true);
	}

	private int normalizeDays(Integer requestedDays) {
		int days = requestedDays == null ? properties.defaultDays() : requestedDays;
		if (days < 1 || days > properties.maxDays()) {
			throw new IllegalArgumentException(
					"days debe estar entre 1 y " + properties.maxDays());
		}
		return days;
	}

	private record Target(long appId, String name, boolean familyShared) {
	}
}
