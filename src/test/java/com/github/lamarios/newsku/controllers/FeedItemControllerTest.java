package com.github.lamarios.newsku.controllers;

import static org.junit.jupiter.api.Assertions.assertFalse;
import static org.junit.jupiter.api.Assertions.assertTrue;

import com.github.lamarios.newsku.TestConfig;
import com.github.lamarios.newsku.TestContainerTest;
import com.github.lamarios.newsku.errors.NewskuException;
import com.github.lamarios.newsku.persistence.entities.FeedItem;
import com.github.lamarios.newsku.services.FeedItemService;
import java.sql.SQLException;
import java.util.Arrays;
import java.util.Comparator;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.context.annotation.Import;

@Import(TestConfig.class)
public class FeedItemControllerTest extends TestContainerTest {
  @Autowired private FeedItemController feedItemController;
  @Autowired private FeedItemService feedItemService;
  @Autowired private FeedController feedController;
  @Autowired private SearchController searchController;
  @LocalServerPort private int port;

  @Test
  public void testFeedItems() throws SQLException, NewskuException {
    String url = "http://localhost:" + port + "/test/rss/one-month-feed";
    var feed = feedController.addFeed(url, true);

    feedItemService.refreshFeedWorker(feed);

    var items = feedItemController.getItems(0L, System.currentTimeMillis(), 0, 9999999);

    assertTrue(items.hasContent());

    assertTrue(items.getContent().stream().noneMatch(FeedItem::isRead));

    feedItemController.readArticles(items.getContent().stream().map(FeedItem::getId).toList());

    items = feedItemController.getItems(0L, System.currentTimeMillis(), 0, 9999999);
    assertTrue(items.getContent().stream().allMatch(FeedItem::isRead));
  }

  @Test
  public void testSearchWithPunctuationAndNonLatinWords() throws NewskuException {
    // no feeds yet, the search must not fail on the empty feed list
    assertTrue(searchController.seeach("anything", 0, 10).isEmpty());

    String url = "http://localhost:" + port + "/test/rss/one-month-feed";
    var feed = feedController.addFeed(url, true);
    feedItemService.refreshFeedWorker(feed);

    var title =
        feedItemController
            .getItems(0L, System.currentTimeMillis(), 0, 1)
            .getContent()
            .getFirst()
            .getTitle();
    // longest word of the title, to not pick a stop word
    var word =
        Arrays.stream(title.split("\\s+"))
            .map(s -> s.replaceAll("[^a-zA-Z0-9]", ""))
            .max(Comparator.comparingInt(String::length))
            .orElseThrow();

    // words that are empty once sanitized used to produce an invalid ts query
    assertFalse(searchController.seeach(word + " - !! 日本", 0, 10).isEmpty());
    assertTrue(searchController.seeach("- !! 日本", 0, 10).isEmpty());
  }
}
