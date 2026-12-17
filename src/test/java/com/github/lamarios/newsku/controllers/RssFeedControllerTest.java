package com.github.lamarios.newsku.controllers;

import static org.junit.jupiter.api.Assertions.*;

import com.github.lamarios.newsku.TestConfig;
import com.github.lamarios.newsku.TestContainerTest;
import com.github.lamarios.newsku.errors.NewskuException;
import com.github.lamarios.newsku.errors.NewskuUserException;
import com.github.lamarios.newsku.models.ApiKeyRequest;
import com.github.lamarios.newsku.models.ApiKeyType;
import com.github.lamarios.newsku.persistence.repositories.ApiKeyRepository;
import com.github.lamarios.newsku.services.ApiKeyService;
import com.github.lamarios.newsku.services.FeedItemService;
import com.github.lamarios.newsku.services.UserService;
import java.io.ByteArrayInputStream;
import java.nio.charset.StandardCharsets;
import javax.xml.parsers.DocumentBuilderFactory;
import kong.unirest.core.HttpResponse;
import kong.unirest.core.Unirest;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.context.annotation.Import;
import org.w3c.dom.Document;
import org.w3c.dom.Element;
import org.w3c.dom.NodeList;

@Import(TestConfig.class)
public class RssFeedControllerTest extends TestContainerTest {
  @Autowired private RssFeedController rssFeedController;
  @Autowired private ApiKeyController apiKeyController;
  @Autowired private FeedController feedController;
  @Autowired private FeedItemController feedItemController;
  @Autowired private FeedItemService feedItemService;
  @Autowired private ApiKeyService apiKeyService;
  @Autowired private ApiKeyRepository apiKeyRepository;
  @Autowired private UserService userService;
  @LocalServerPort private int port;

  @AfterEach
  public void tearDown() {
    apiKeyRepository.deleteAll();
  }

  @Test
  public void testEnableRegenerateDisable() throws NewskuUserException {
    assertFalse(rssFeedController.getStatus().enabled());
    assertNull(rssFeedController.getStatus().key());

    var enabled = rssFeedController.enable();
    assertTrue(enabled.enabled());
    assertTrue(enabled.key().startsWith(ApiKeyService.RSS_KEY_PREFIX));
    // the key can be shown again later
    assertEquals(enabled.key(), rssFeedController.getStatus().key());

    // listed with the other keys so the user can see when it was last used
    var keys = apiKeyController.getApiKeys();
    assertEquals(1, keys.size());
    assertEquals(ApiKeyType.rss, keys.getFirst().getType());
    assertNull(keys.getFirst().getExpiresAt());

    // but can't be deleted from there
    String rssKeyId = keys.getFirst().getId();
    assertThrows(NewskuUserException.class, () -> apiKeyController.deleteApiKey(rssKeyId));

    // enabling again replaces the key
    var regenerated = rssFeedController.enable();
    assertNotEquals(enabled.key(), regenerated.key());
    assertEquals(1, apiKeyController.getApiKeys().size());
    assertTrue(apiKeyService.getUserFromKey(enabled.key(), ApiKeyType.rss).isEmpty());
    assertTrue(apiKeyService.getUserFromKey(regenerated.key(), ApiKeyType.rss).isPresent());

    // standard keys are unaffected
    apiKeyController.createApiKey(new ApiKeyRequest("standard", null));
    assertEquals(2, apiKeyController.getApiKeys().size());

    assertFalse(rssFeedController.disable().enabled());
    assertFalse(rssFeedController.getStatus().enabled());
    assertTrue(apiKeyService.getUserFromKey(regenerated.key(), ApiKeyType.rss).isEmpty());
    assertEquals(ApiKeyType.standard, apiKeyController.getApiKeys().getFirst().getType());
  }

  @Test
  public void testFeedContent() throws Exception {
    var feed =
        feedController.addFeed("http://localhost:" + port + "/test/rss/one-month-feed", true);
    feedItemService.refreshFeedWorker(feed);

    var allItems =
        feedItemController.getItems(0L, System.currentTimeMillis(), 0, 9999).getContent();
    assertFalse(allItems.isEmpty());

    // only items above the minimum importance make it to the feed
    int minImportance = 50;
    userService.getCurrentUser().setMinimumImportance(minImportance);
    long expected = allItems.stream().filter(i -> i.getImportance() >= minImportance).count();

    String key = rssFeedController.enable().key();
    var response = Unirest.get(feedUrl()).queryString("key", key).asString();
    assertEquals(200, response.getStatus());
    assertTrue(response.getHeaders().getFirst("Content-Type").startsWith("application/rss+xml"));

    Document xml = parse(response.getBody());
    NodeList items = xml.getElementsByTagName("item");
    assertEquals(expected, items.getLength());

    for (int i = 0; i < items.getLength(); i++) {
      Element item = (Element) items.item(i);
      String id = text(item, "guid");
      var feedItem = allItems.stream().filter(f -> f.getId().equals(id)).findFirst().orElseThrow();
      assertTrue(feedItem.getImportance() >= minImportance);
      assertEquals(feedItem.getUrl(), text(item, "link"));
      assertEquals(
          "false",
          ((Element) item.getElementsByTagName("guid").item(0)).getAttribute("isPermaLink"));
      assertEquals(
          feed.getUrl(),
          ((Element) item.getElementsByTagName("source").item(0)).getAttribute("url"));
    }

    // readers polling the feed get a 304 when nothing changed
    String etag = response.getHeaders().getFirst("ETag");
    assertNotNull(etag);
    var notModified =
        Unirest.get(feedUrl()).queryString("key", key).header("If-None-Match", etag).asString();
    assertEquals(304, notModified.getStatus());

    // using the feed shows up on the key
    assertNotNull(apiKeyController.getApiKeys().getFirst().getLastUsed());
  }

  @Test
  public void testFeedWithoutSubscriptions() throws Exception {
    String key = rssFeedController.enable().key();
    var response = Unirest.get(feedUrl()).queryString("key", key).asString();
    assertEquals(200, response.getStatus());
    assertEquals(0, parse(response.getBody()).getElementsByTagName("item").getLength());
  }

  @Test
  public void testKeyIsOnlyAcceptedOnTheFeed() throws NewskuException {
    String rssKey = rssFeedController.enable().key();
    String standardKey = apiKeyController.createApiKey(new ApiKeyRequest("standard", null)).key();
    String usersUrl = "http://localhost:" + port + "/api/users";

    assertEquals(401, Unirest.get(feedUrl()).asString().getStatus());
    assertEquals(401, get(feedUrl(), "nsk_rss_wrongkey").getStatus());

    // the RSS key can't be used anywhere else, neither as a header nor as a query parameter
    assertEquals(401, Unirest.get(usersUrl).header("Authorization", rssKey).asString().getStatus());
    assertEquals(401, get(usersUrl, rssKey).getStatus());
    assertEquals(401, get(feedUrl() + "/settings", rssKey).getStatus());

    // standard keys aren't accepted in the URL
    assertEquals(401, get(feedUrl(), standardKey).getStatus());
    assertEquals(401, get(usersUrl, standardKey).getStatus());

    // once replaced or disabled, the old URL stops working
    assertEquals(200, get(feedUrl(), rssKey).getStatus());
    String newKey = rssFeedController.enable().key();
    assertEquals(401, get(feedUrl(), rssKey).getStatus());
    assertEquals(200, get(feedUrl(), newKey).getStatus());
    rssFeedController.disable();
    assertEquals(401, get(feedUrl(), newKey).getStatus());
  }

  private String feedUrl() {
    return "http://localhost:" + port + RssFeedController.RSS_PATH;
  }

  private HttpResponse<String> get(String url, String key) {
    return Unirest.get(url).queryString(RssFeedController.KEY_PARAM, key).asString();
  }

  private Document parse(String body) throws Exception {
    return DocumentBuilderFactory.newInstance()
        .newDocumentBuilder()
        .parse(new ByteArrayInputStream(body.getBytes(StandardCharsets.UTF_8)));
  }

  private String text(Element element, String tag) {
    return element.getElementsByTagName(tag).item(0).getTextContent();
  }
}
