package com.github.lamarios.newsku.services;

import com.github.lamarios.newsku.persistence.entities.Feed;
import com.github.lamarios.newsku.persistence.entities.FeedItem;
import com.github.lamarios.newsku.persistence.entities.User;
import com.github.lamarios.newsku.persistence.repositories.FeedItemRepository;
import com.github.lamarios.newsku.persistence.repositories.FeedRepository;
import java.io.StringWriter;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.security.NoSuchAlgorithmException;
import java.time.Instant;
import java.time.ZoneOffset;
import java.time.format.DateTimeFormatter;
import java.util.HexFormat;
import java.util.List;
import java.util.regex.Pattern;
import javax.xml.stream.XMLOutputFactory;
import javax.xml.stream.XMLStreamException;
import javax.xml.stream.XMLStreamWriter;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

/**
 * Builds a single RSS feed out of all the current user's feeds, with only the items above the
 * user's minimum importance
 */
@Service
public class RssFeedService {
  public static final int DEFAULT_LIMIT = 100;
  public static final int MAX_LIMIT = 500;
  private static final String MEDIA_NS = "http://search.yahoo.com/mrss/";
  // characters that are not allowed in XML 1.0, feed content sometimes contains them
  private static final Pattern INVALID_XML_CHARS =
      Pattern.compile(
          "[^\\u0009\\u000A\\u000D\\u0020-\\uD7FF\\uE000-\\uFFFD\\x{10000}-\\x{10FFFF}]");

  private final FeedRepository feedRepository;
  private final FeedItemRepository feedItemRepository;
  private final UserService userService;

  /** Items of the feed, with an ETag so readers polling it get a 304 when nothing changed */
  public record RssFeed(List<FeedItem> items, String etag) {}

  @Autowired
  public RssFeedService(
      FeedRepository feedRepository,
      FeedItemRepository feedItemRepository,
      UserService userService) {
    this.feedRepository = feedRepository;
    this.feedItemRepository = feedItemRepository;
    this.userService = userService;
  }

  /** Most recent items of the current user's feeds that are above the minimum importance */
  @Transactional(readOnly = true)
  public RssFeed getFeed(int limit) {
    User user = userService.getCurrentUser();
    List<Feed> feeds = feedRepository.getFeedsByUser(user);

    List<FeedItem> items =
        feeds.isEmpty()
            ? List.of()
            : feedItemRepository.findByFeedInAndImportanceGreaterThanEqual(
                feeds,
                user.getMinimumImportance(),
                PageRequest.of(
                    0,
                    Math.clamp(limit, 1, MAX_LIMIT),
                    Sort.by(Sort.Direction.DESC, "timeCreated")));

    return new RssFeed(items, etag(items));
  }

  /**
   * Renders the items as an RSS 2.0 document
   *
   * @param link the link of the channel, the URL of the Newsku web app
   */
  public String toXml(List<FeedItem> items, String link) {
    try {
      StringWriter out = new StringWriter();
      XMLStreamWriter xml = XMLOutputFactory.newFactory().createXMLStreamWriter(out);

      xml.writeStartDocument("UTF-8", "1.0");
      xml.writeStartElement("rss");
      xml.writeAttribute("version", "2.0");
      xml.writeNamespace("media", MEDIA_NS);

      xml.writeStartElement("channel");
      element(xml, "title", "Newsku");
      element(xml, "link", link);
      element(xml, "description", "Your most important news, ranked by Newsku");
      element(xml, "lastBuildDate", date(System.currentTimeMillis()));

      for (FeedItem item : items) {
        writeItem(xml, item);
      }

      xml.writeEndElement(); // channel
      xml.writeEndElement(); // rss
      xml.writeEndDocument();
      xml.close();

      return out.toString();
    } catch (XMLStreamException e) {
      throw new IllegalStateException("Couldn't write RSS feed", e);
    }
  }

  private void writeItem(XMLStreamWriter xml, FeedItem item) throws XMLStreamException {
    xml.writeStartElement("item");

    element(xml, "title", item.getTitle());
    element(xml, "link", item.getUrl());
    element(
        xml,
        "description",
        item.getDescription() != null && !item.getDescription().isBlank()
            ? item.getDescription()
            : item.getContent());
    element(xml, "pubDate", date(item.getTimeCreated()));

    xml.writeStartElement("guid");
    xml.writeAttribute("isPermaLink", "false");
    xml.writeCharacters(item.getId());
    xml.writeEndElement();

    // the feed the item comes from, readers show it as the item's source
    Feed feed = item.getFeed();
    if (feed != null && feed.getUrl() != null) {
      xml.writeStartElement("source");
      xml.writeAttribute("url", clean(feed.getUrl()));
      xml.writeCharacters(clean(feed.getName() != null ? feed.getName() : feed.getUrl()));
      xml.writeEndElement();
    }

    if (item.getTags() != null) {
      for (String tag : item.getTags()) {
        element(xml, "category", tag);
      }
    }

    if (item.getImageUrl() != null && !item.getImageUrl().isBlank()) {
      xml.writeEmptyElement("media", "content", MEDIA_NS);
      xml.writeAttribute("url", clean(item.getImageUrl()));
      xml.writeAttribute("medium", "image");
    }

    xml.writeEndElement(); // item
  }

  /** Writes a text element, skipped when there's no value */
  private void element(XMLStreamWriter xml, String name, String value) throws XMLStreamException {
    if (value == null) {
      return;
    }
    xml.writeStartElement(name);
    xml.writeCharacters(clean(value));
    xml.writeEndElement();
  }

  private String clean(String value) {
    return INVALID_XML_CHARS.matcher(value).replaceAll("");
  }

  private String date(long epochMillis) {
    return DateTimeFormatter.RFC_1123_DATE_TIME.format(
        Instant.ofEpochMilli(epochMillis).atZone(ZoneOffset.UTC));
  }

  /** Changes whenever the list of items changes, e.g. new items or a new minimum importance */
  private String etag(List<FeedItem> items) {
    try {
      MessageDigest digest = MessageDigest.getInstance("SHA-256");
      for (FeedItem item : items) {
        digest.update(item.getId().getBytes(StandardCharsets.UTF_8));
        digest.update((byte) 0);
      }
      return "\"" + HexFormat.of().formatHex(digest.digest(), 0, 16) + "\"";
    } catch (NoSuchAlgorithmException e) {
      throw new IllegalStateException(e);
    }
  }
}
