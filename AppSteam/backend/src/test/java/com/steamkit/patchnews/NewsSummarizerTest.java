package com.steamkit.patchnews;

import org.junit.jupiter.api.Test;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

class NewsSummarizerTest {

	private final NewsSummarizer summarizer = new NewsSummarizer();

	@Test
	void limpiaHtmlYDecodificaEntidades() {
		NewsSummarizer.Summary summary = summarizer.summarize(
				"<p>Se corrige un fallo &amp; se mejora el rendimiento.</p>");

		assertEquals("Se corrige un fallo & se mejora el rendimiento.", summary.text());
		assertFalse(summary.truncated());
	}

	@Test
	void convierteBbcodeEnTextoPlano() {
		NewsSummarizer.Summary summary = summarizer.summarize(
				"[b]Cambios[/b][list][*]Estabilidad del servidor[*]Correcciones de traduccion[/list]"
						+ "[img]https://example.com/img.png[/img]");

		assertEquals("Cambios Estabilidad del servidor Correcciones de traduccion", summary.text());
		assertFalse(summary.text().contains("["));
		assertFalse(summary.text().contains("img"));
	}

	@Test
	void anadeBulletsQueNoEstanEnElParrafoDeEntrada() {
		NewsSummarizer.Summary summary = summarizer.summarize(
				"<p>Notas del parche de diciembre con novedades importantes.</p>"
						+ "<ul><li>Nuevo mapa</li><li>Bajas de rendimiento corregidas</li></ul>");

		assertTrue(summary.text().startsWith("Notas del parche de diciembre con novedades importantes."));
		assertTrue(summary.text().contains("• Nuevo mapa"));
		assertTrue(summary.text().contains("• Bajas de rendimiento corregidas"));
		assertFalse(summary.truncated());
	}

	@Test
	void noDuplicaBulletsQueYaEstanEnElTexto() {
		NewsSummarizer.Summary summary = summarizer.summarize(
				"<p>Incluye nuevo mapa.</p><ul><li>Incluye nuevo mapa</li><li>Otro cambio</li></ul>");

		assertEquals("Incluye nuevo mapa. • Otro cambio", summary.text());
	}

	@Test
	void conservaElTextoDeLosEnlacesBbcode() {
		NewsSummarizer.Summary summary = summarizer.summarize(
				"[url=https://example.com]notas completas[/url] y mas detalles.");

		assertEquals("notas completas y mas detalles.", summary.text());
	}

	@Test
	void truncaContenidosLargosYLoIndica() {
		String longText = ("Esta es una frase bastante larga para rellenar el resumen automatico ").repeat(15);
		NewsSummarizer.Summary summary = summarizer.summarize("<p>" + longText + "</p>");

		assertTrue(summary.truncated());
		assertTrue(summary.text().endsWith("…"));
		assertTrue(summary.text().length() <= NewsSummarizer.MAX_LENGTH);
	}

	@Test
	void contenidoNuloOVacioDevuelveResumenVacio() {
		assertEquals(new NewsSummarizer.Summary("", false), summarizer.summarize(null));
		assertEquals(new NewsSummarizer.Summary("", false), summarizer.summarize("   "));
		assertEquals(new NewsSummarizer.Summary("", false), summarizer.summarize("<img src='x.png'>"));
	}

	@Test
	void tomaSoloLosParrafosQueCabenEnElLimite() {
		String p1 = "Primer parrafo corto.";
		String p2 = "Segundo parrafo mucho mas largo que ya no cabe en el objetivo de la entradilla del resumen "
				+ "porque supera ampliamente los doscientos caracteres permitidos y ademas sigue creciendo "
				+ "para que no haya duda alguna de que no cabe en la entradilla.";
		NewsSummarizer.Summary summary = summarizer.summarize("<p>" + p1 + "</p><p>" + p2 + "</p>");

		assertEquals(p1, summary.text());
		assertTrue(summary.truncated());
	}

	@Test
	void textoLargoSinPuntuacionSeCortaPorPalabra() {
		String longText = "palabra ".repeat(80).trim();
		NewsSummarizer.Summary summary = summarizer.summarize(longText);

		assertTrue(summary.truncated());
		assertTrue(summary.text().length() <= NewsSummarizer.MAX_LENGTH);
		assertTrue(summary.text().endsWith("…"));
	}
}
