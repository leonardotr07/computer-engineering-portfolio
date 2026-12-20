package com.steamkit.patchnews;

import java.time.Instant;
import java.util.ArrayList;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;
import java.util.Set;
import java.util.concurrent.ConcurrentHashMap;
import java.util.concurrent.CopyOnWriteArrayList;

import com.steamkit.patchnews.PatchNewsModels.GamePatches;
import com.steamkit.patchnews.PatchNewsModels.PatchesResponse;
import com.steamkit.shared.steam.SteamApiException;
import com.steamkit.shared.steam.SteamClient;
import com.steamkit.shared.steam.dto.NewsForAppResponse.NewsItem;
import com.steamkit.shared.steam.dto.OwnedGamesResponse;
import com.steamkit.shared.steam.dto.RecentlyPlayedGamesResponse;
import com.steamkit.shared.steam.dto.StoreSearchResponse;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertNotNull;
import static org.junit.jupiter.api.Assertions.assertNull;
import static org.junit.jupiter.api.Assertions.assertThrows;
import static org.junit.jupiter.api.Assertions.assertTrue;

class PatchNewsServiceTest {

	private static final long DAY_SECONDS = 86_400L;

	private FakeSteamClient steamClient;
	private PatchNewsService service;

	@BeforeEach
	void setUp() {
		steamClient = new FakeSteamClient();
		PatchNewsProperties properties = new PatchNewsProperties(2, 2, 10, 2, 30, 90, 2);
		service = new PatchNewsService(
				steamClient,
				new CachedNewsFetcher(steamClient),
				new NewsSummarizer(),
				properties);
	}

	@Test
	void filtraNoticiasAntiguasOrdenaPorFechaYArmaElResumen() {
		long now = Instant.now().getEpochSecond();
		steamClient.news(730,
				news("old", "Nota antigua", "<p>Contenido viejo.</p>", now - 40 * DAY_SECONDS),
				news("r1", "Reciente 1", "<p>Se corrige un fallo importante.</p>", now - 3_600),
				news("r2", "Reciente 2", "<p>Nota mas antigua pero en rango.</p>", now - 7_200));

		PatchesResponse response = service.getPatchesByAppIds(List.of(730L), null);

		assertEquals("Datos de Steam", response.attribution());
		assertEquals(30, response.days());
		assertNotNull(response.generatedAt());
		assertEquals(1, response.games().size());

		GamePatches game = response.games().getFirst();
		assertEquals(730L, game.appId());
		assertNull(game.name(), "En modo appIds no se conoce el nombre del juego");
		assertNull(game.note());
		assertEquals(2, game.patches().size());
		assertEquals("Reciente 1", game.patches().getFirst().title());
		assertEquals("Reciente 2", game.patches().get(1).title());
		assertEquals(Instant.ofEpochSecond(now - 3_600), game.patches().getFirst().publishedAt());
		assertEquals("Se corrige un fallo importante.", game.patches().getFirst().summary());
		assertFalse(game.patches().getFirst().truncated());
		assertTrue(game.patches().getFirst().automatic());
	}

	@Test
	void limitaNoticiasPorJuego() {
		long now = Instant.now().getEpochSecond();
		steamClient.news(730,
				news("1", "T1", "<p>Uno.</p>", now - 10),
				news("2", "T2", "<p>Dos.</p>", now - 20),
				news("3", "T3", "<p>Tres.</p>", now - 30));

		PatchesResponse response = service.getPatchesByAppIds(List.of(730L), 30);

		List<String> titles = response.games().getFirst().patches().stream()
				.map(PatchNewsModels.PatchItem::title).toList();
		assertEquals(List.of("T1", "T2"), titles);
	}

	@Test
	void ordenaJuegosPorNoticiaMasReciente() {
		long now = Instant.now().getEpochSecond();
		steamClient.news(730, news("1", "Vieja", "<p>Uno.</p>", now - 7_200));
		steamClient.news(731, news("2", "Nueva", "<p>Dos.</p>", now - 60));

		PatchesResponse response = service.getPatchesByAppIds(List.of(730L, 731L), 30);

		assertEquals(731L, response.games().get(0).appId());
		assertEquals(730L, response.games().get(1).appId());
	}

	@Test
	void contenidoVacioUsaMensajePorDefecto() {
		long now = Instant.now().getEpochSecond();
		steamClient.news(730, news("1", "Sin cuerpo", null, now - 60));

		PatchNewsModels.PatchItem patch = service.getPatchesByAppIds(List.of(730L), 30)
				.games().getFirst().patches().getFirst();

		assertEquals(NewsSummarizer.EMPTY_CONTENT_MESSAGE, patch.summary());
		assertFalse(patch.truncated());
	}

	@Test
	void urlAusenteUsaLaUrlDeNoticiasDeSteam() {
		long now = Instant.now().getEpochSecond();
		NewsItem noUrl = new NewsItem("1", "Sin url", null, "Valve", "<p>Texto.</p>", "Feed", now - 60);
		steamClient.news(730, noUrl);

		PatchNewsModels.PatchItem patch = service.getPatchesByAppIds(List.of(730L), 30)
				.games().getFirst().patches().getFirst();

		assertEquals("https://store.steampowered.com/news/app/730", patch.url());
	}

	@Test
	void falloParcialDevuelveNotaEnElJuegoQueFalla() {
		long now = Instant.now().getEpochSecond();
		steamClient.news(730, news("1", "OK", "<p>Bien.</p>", now - 60));
		steamClient.failingApps().add(731L);

		PatchesResponse response = service.getPatchesByAppIds(List.of(730L, 731L), 30);

		assertEquals(2, response.games().size());
		GamePatches ok = findGame(response, 730L);
		GamePatches failed = findGame(response, 731L);

		assertNull(ok.note());
		assertEquals(1, ok.patches().size());
		assertNotNull(failed.note());
		assertTrue(failed.patches().isEmpty());
	}

	@Test
	void siTodosFallanLanzaSteamApiException() {
		steamClient.failingApps().add(731L);

		assertThrows(SteamApiException.class, () -> service.getPatchesByAppIds(List.of(731L), 30));
	}

	@Test
	void modoSteamIdTomaLosJuegosMasRecientesYUsaSusNombres() {
		long now = Instant.now().getEpochSecond();
		steamClient.library(new OwnedGamesResponse.Response(3L, List.of(
				new OwnedGamesResponse.Game(1L, "Juego Nunca Jugado", 0L, 100L, false),
				new OwnedGamesResponse.Game(2L, "Juego B", 300L, 300L, false),
				new OwnedGamesResponse.Game(3L, "Juego C", 100L, 200L, false))));
		// Juego C tiene la noticia mas reciente, pero Juego B se jugo despues:
		// en modo steamId manda el orden de ultimo jugado.
		steamClient.news(2, news("b", "Parche B", "<p>Contenido B.</p>", now - 60));
		steamClient.news(3, news("c", "Parche C", "<p>Contenido C.</p>", now - 10));

		PatchesResponse response = service.getPatchesBySteamId(76561197960287930L, 30);

		assertEquals(2, response.games().size());
		assertFalse(steamClient.newsCalls().contains(1L), "Los juegos fuera del limite no se consultan");
		assertEquals("Juego B", response.games().get(0).name());
		assertEquals(2L, response.games().get(0).appId());
		assertEquals("Parche B", response.games().get(0).patches().getFirst().title());
		assertEquals("Juego C", response.games().get(1).name());
		assertEquals(3L, response.games().get(1).appId());
		assertFalse(response.games().get(0).familyShared());
		assertNull(response.note());
		assertTrue(steamClient.recentCalls().isEmpty(),
				"Con rtime_last_played no hace falta GetRecentlyPlayedGames");
	}

	@Test
	void modoSteamIdIncluyeJuegosPrestadosDeBibliotecaFamiliar() {
		long now = Instant.now().getEpochSecond();
		steamClient.library(new OwnedGamesResponse.Response(2L, List.of(
				new OwnedGamesResponse.Game(10L, "Juego Propio", 50L, now - 500, false),
				new OwnedGamesResponse.Game(11L, "Juego Prestado", 80L, now - 100, true))));
		steamClient.news(10, news("p", "Parche propio", "<p>Contenido propio.</p>", now - 200));
		steamClient.news(11, news("f", "Parche prestado", "<p>Contenido prestado.</p>", now - 200));

		PatchesResponse response = service.getPatchesBySteamId(76561197960287930L, 30);

		assertEquals(2, response.games().size());
		assertEquals(11L, response.games().get(0).appId());
		assertEquals("Juego Prestado", response.games().get(0).name());
		assertTrue(response.games().get(0).familyShared());
		assertEquals(10L, response.games().get(1).appId());
		assertFalse(response.games().get(1).familyShared());
	}

	@Test
	void modoSteamIdSinRtimeUsaActividadRecienteYAproximaElOrden() {
		steamClient.library(new OwnedGamesResponse.Response(3L, List.of(
				new OwnedGamesResponse.Game(70L, "Half-Life", 0L, null, false),
				new OwnedGamesResponse.Game(5037200L, "just volleyball (owned)", 1148L, 0L, true),
				new OwnedGamesResponse.Game(230410L, "Warframe", 38185L, null, false))));
		steamClient.recent(new RecentlyPlayedGamesResponse.Response(3L, List.of(
				new RecentlyPlayedGamesResponse.Game(70L, "Half-Life", 5L, 0L),
				new RecentlyPlayedGamesResponse.Game(5037200L, "just volleyball", 774L, 1148L),
				new RecentlyPlayedGamesResponse.Game(230410L, null, 469L, 38185L))));
		steamClient.news(5037200L, news("jv", "Parche just volleyball", "<p>Novedades.</p>", Instant.now().getEpochSecond() - 60));

		PatchesResponse response = service.getPatchesBySteamId(76561198338274005L, 30);

		// maxLibraryGames del fixture de test es 2 y manda playtime_2weeks.
		assertEquals(2, response.games().size());
		assertEquals(5037200L, response.games().get(0).appId());
		assertEquals("just volleyball", response.games().get(0).name());
		assertTrue(response.games().get(0).familyShared());
		assertEquals(230410L, response.games().get(1).appId());
		assertEquals("Warframe", response.games().get(1).name(), "Usa el nombre de la biblioteca si falta en recientes");
		assertFalse(response.games().get(1).familyShared());
		assertEquals(PatchNewsService.RECENT_ORDER_NOTE, response.note());
		assertEquals(List.of("76561198338274005:0"), steamClient.recentCalls());
	}

	@Test
	void modoSteamIdSinActividadRecienteNoDevuelveJuegosArbitrarios() {
		steamClient.library(new OwnedGamesResponse.Response(2L, List.of(
				new OwnedGamesResponse.Game(70L, "Half-Life", 0L, 0L, false),
				new OwnedGamesResponse.Game(220L, "Half-Life 2", 0L, null, false))));

		PatchesResponse response = service.getPatchesBySteamId(76561199239119536L, 30);

		assertTrue(response.games().isEmpty());
		assertEquals(PatchNewsService.NO_RECENT_ACTIVITY_NOTE, response.note());
		assertTrue(steamClient.newsCalls().isEmpty());
		assertEquals(1, steamClient.recentCalls().size());
	}

	@Test
	void modoSteamIdPropagaErrorDePerfilPrivado() {
		steamClient.libraryError(new IllegalArgumentException("El perfil de Steam no es publico"));

		IllegalArgumentException ex = assertThrows(IllegalArgumentException.class,
				() -> service.getPatchesBySteamId(76561197960287930L, 30));
		assertTrue(ex.getMessage().contains("publico"));
	}

	@Test
	void validaDaysYListaDeAppIds() {
		assertThrows(IllegalArgumentException.class, () -> service.getPatchesByAppIds(List.of(), 30));
		assertThrows(IllegalArgumentException.class,
				() -> service.getPatchesByAppIds(List.of(1L, 2L, 3L), 30));
		assertThrows(IllegalArgumentException.class,
				() -> service.getPatchesByAppIds(List.of(730L), 0));
		assertThrows(IllegalArgumentException.class,
				() -> service.getPatchesByAppIds(List.of(730L), 91));

		assertEquals(90, service.getPatchesByAppIds(List.of(730L), 90).days());
		assertEquals(30, service.getPatchesByAppIds(List.of(730L), null).days());
	}

	private static GamePatches findGame(PatchesResponse response, long appId) {
		return response.games().stream()
				.filter(game -> game.appId() == appId)
				.findFirst()
				.orElseThrow();
	}

	private static NewsItem news(String gid, String title, String contents, long date) {
		return new NewsItem(gid, title, "https://store.steampowered.com/news/app/730/view/" + gid,
				"Valve", contents, "Feed", date);
	}

	private static final class FakeSteamClient implements SteamClient {

		private final Map<Long, List<NewsItem>> newsByApp = new ConcurrentHashMap<>();
		private final Set<Long> failingApps = ConcurrentHashMap.newKeySet();
		private final List<Long> newsCalls = new CopyOnWriteArrayList<>();
		private OwnedGamesResponse.Response library;
		private RuntimeException libraryError;
		private RecentlyPlayedGamesResponse.Response recent = new RecentlyPlayedGamesResponse.Response(0L, List.of());
		private RuntimeException recentError;
		private final List<String> recentCalls = new CopyOnWriteArrayList<>();

		void news(long appId, NewsItem... items) {
			newsByApp.put(appId, List.of(items));
		}

		void recent(long... appIds) {
			List<RecentlyPlayedGamesResponse.Game> games = new ArrayList<>();
			long twoWeeks = appIds.length * 100L;
			for (long appId : appIds) {
				games.add(new RecentlyPlayedGamesResponse.Game(appId, "Reciente " + appId, twoWeeks, 10L));
				twoWeeks -= 100L;
			}
			this.recent = new RecentlyPlayedGamesResponse.Response((long) games.size(), games);
		}

		void recent(RecentlyPlayedGamesResponse.Response recent) {
			this.recent = recent;
		}

		void recentError(RuntimeException recentError) {
			this.recentError = recentError;
		}

		List<String> recentCalls() {
			return recentCalls;
		}

		Set<Long> failingApps() {
			return failingApps;
		}

		List<Long> newsCalls() {
			return newsCalls;
		}

		void library(OwnedGamesResponse.Response library) {
			this.library = library;
		}

		void libraryError(RuntimeException libraryError) {
			this.libraryError = libraryError;
		}

		@Override
		public List<NewsItem> getNewsForApp(long appId, int count) {
			newsCalls.add(appId);
			if (failingApps.contains(appId)) {
				throw new SteamApiException("fallo simulado");
			}
			return newsByApp.getOrDefault(appId, List.of());
		}

		@Override
		public OwnedGamesResponse.Response getOwnedGames(long steamId) {
			if (libraryError != null) {
				throw libraryError;
			}
			return library;
		}

		@Override
		public RecentlyPlayedGamesResponse.Response getRecentlyPlayedGames(long steamId, int count) {
			recentCalls.add(steamId + ":" + count);
			if (recentError != null) {
				throw recentError;
			}
			return recent;
		}

		@Override
		public List<StoreSearchResponse.Item> searchStore(String term) {
			return List.of();
		}
	}
}
