package com.steamkit.patchnews;

import java.util.ArrayList;
import java.util.List;
import java.util.Locale;
import java.util.regex.Pattern;

import org.jsoup.Jsoup;
import org.jsoup.nodes.Document;
import org.jsoup.nodes.Element;
import org.springframework.stereotype.Component;

/**
 * Limpia y resume heuristicamente el contenido de una noticia de Steam
 * (sin LLM). Ver CONTEXTO.md §4.5 (idea 17).
 *
 * Pasos:
 *  1. Quita BBCode de Steam (imagenes/videos, etiquetas [url=...] -> texto,
 *     [*] -> <li>, [list] -> <ul>, resto de etiquetas -> espacio).
 *  2. Jsoup elimina HTML/scripts y decodifica entidades.
 *  3. Toma la primera frase/parrafo hasta ~200 caracteres.
 *  4. Anade hasta 2 bullets (<li>) que no esten ya en el texto.
 *  5. Trunca el resultado a 300 caracteres respetando palabras y anade "…".
 */
@Component
public class NewsSummarizer {

	public static final int MAX_LENGTH = 300;
	static final int LEAD_TARGET = 200;
	static final int MAX_BULLETS = 2;
	static final int MAX_BULLET_LENGTH = 100;
	static final String EMPTY_CONTENT_MESSAGE = "Sin contenido disponible en esta noticia.";

	private static final Pattern MEDIA_BBCODE = Pattern.compile(
			"\\[(img|video|previewyoutube|youtube)[^\\]]*].*?\\[/\\1]",
			Pattern.CASE_INSENSITIVE | Pattern.DOTALL);
	private static final Pattern HR_BBCODE = Pattern.compile("\\[hr[^\\]]*]", Pattern.CASE_INSENSITIVE);
	private static final Pattern URL_WITH_ARG = Pattern.compile(
			"\\[url=[^\\]]*](.*?)\\[/url]", Pattern.CASE_INSENSITIVE | Pattern.DOTALL);
	private static final Pattern URL_SIMPLE = Pattern.compile(
			"\\[url](.*?)\\[/url]", Pattern.CASE_INSENSITIVE | Pattern.DOTALL);
	private static final Pattern BULLET_TAG = Pattern.compile("\\[\\*]", Pattern.CASE_INSENSITIVE);
	private static final Pattern LIST_OPEN = Pattern.compile("\\[list[^\\]]*]", Pattern.CASE_INSENSITIVE);
	private static final Pattern LIST_CLOSE = Pattern.compile("\\[/list]", Pattern.CASE_INSENSITIVE);
	private static final Pattern BBCODE_TAG = Pattern.compile("\\[/?[a-zA-Z0-9*_]+(?:=[^\\]]*)?]");
	private static final Pattern WHITESPACE = Pattern.compile("\\s+");
	private static final Pattern SENTENCE_BREAK = Pattern.compile("(?<=[.!?])\\s+");
	private static final Pattern TRAILING_PUNCTUATION = Pattern.compile("[,;:\\-]+$");

	public record Summary(String text, boolean truncated) {
	}

	record Cut(String text, boolean truncated) {
	}

	public Summary summarize(String rawContents) {
		if (rawContents == null || rawContents.isBlank()) {
			return new Summary("", false);
		}

		Document doc = Jsoup.parse(stripBbcode(rawContents));
		doc.select("script, style, noscript, iframe, img, video, svg, picture, source").remove();

		List<String> bullets = new ArrayList<>();
		for (Element li : doc.select("li")) {
			String text = clean(li.text());
			if (!text.isBlank() && !bullets.contains(text)) {
				bullets.add(text);
			}
		}

		List<String> paragraphs = new ArrayList<>();
		for (Element p : doc.select("p")) {
			String text = clean(p.text());
			if (!text.isBlank() && !paragraphs.contains(text)) {
				paragraphs.add(text);
			}
		}

		String whole = clean(doc.body() != null ? doc.body().text() : doc.text());
		if (whole.isBlank() && bullets.isEmpty()) {
			return new Summary("", false);
		}

		String source = paragraphs.isEmpty() ? whole : String.join(" ", paragraphs);
		if (source.isBlank()) {
			source = whole;
		}

		String lead = takeSentences(source, LEAD_TARGET);
		if (lead.isBlank()) {
			lead = source;
		}

		String lowerLead = lead.toLowerCase(Locale.ROOT);
		List<String> candidates = new ArrayList<>();
		for (String bullet : bullets) {
			if (!lowerLead.contains(bullet.toLowerCase(Locale.ROOT))) {
				candidates.add(bullet);
			}
		}

		StringBuilder combined = new StringBuilder(lead);
		boolean bulletTruncated = false;
		List<String> usedBullets = candidates.stream().limit(MAX_BULLETS).toList();
		for (String bullet : usedBullets) {
			Cut cut = cutWords(bullet, MAX_BULLET_LENGTH);
			bulletTruncated |= cut.truncated();
			combined.append(" • ").append(cut.text());
		}

		Cut finalCut = cutWords(combined.toString(), MAX_LENGTH);
		boolean truncated = finalCut.truncated()
				|| bulletTruncated
				|| lead.length() < source.length()
				|| candidates.size() > usedBullets.size();
		return new Summary(finalCut.text(), truncated);
	}

	/** Normaliza el texto plano final: espacios colapsados y sin recortes. */
	static String clean(String text) {
		return text == null ? "" : WHITESPACE.matcher(text).replaceAll(" ").trim();
	}

	/**
	 * Convierte el BBCode tipico de las noticias de Steam en HTML minimo
	 * (solo <ul>/<li> para conservar los bullets) y elimina el resto.
	 */
	static String stripBbcode(String raw) {
		String s = MEDIA_BBCODE.matcher(raw).replaceAll(" ");
		s = HR_BBCODE.matcher(s).replaceAll(" ");
		s = URL_WITH_ARG.matcher(s).replaceAll("$1");
		s = URL_SIMPLE.matcher(s).replaceAll("$1");
		s = BULLET_TAG.matcher(s).replaceAll("<li>");
		s = LIST_OPEN.matcher(s).replaceAll("<ul>");
		s = LIST_CLOSE.matcher(s).replaceAll("</ul>");
		s = BBCODE_TAG.matcher(s).replaceAll(" ");
		return s;
	}

	private static String takeSentences(String text, int max) {
		String[] sentences = SENTENCE_BREAK.split(text);
		StringBuilder sb = new StringBuilder();
		for (String sentence : sentences) {
			if (sb.isEmpty()) {
				sb.append(sentence);
				continue;
			}
			if (sb.length() + 1 + sentence.length() > max) {
				break;
			}
			sb.append(' ').append(sentence);
		}
		return sb.toString();
	}

	/** Recorta a max caracteres (el "…" cuenta dentro del limite) por limite de palabra. */
	static Cut cutWords(String text, int max) {
		if (text.length() <= max) {
			return new Cut(text, false);
		}
		int limit = Math.max(1, max - 1);
		int cut = text.lastIndexOf(' ', limit);
		if (cut <= 0) {
			cut = limit;
		}
		String sub = text.substring(0, cut).stripTrailing();
		sub = TRAILING_PUNCTUATION.matcher(sub).replaceAll("").stripTrailing();
		return new Cut(sub + "…", true);
	}
}
