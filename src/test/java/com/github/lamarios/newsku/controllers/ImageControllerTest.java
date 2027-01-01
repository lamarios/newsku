package com.github.lamarios.newsku.controllers;

import static org.junit.jupiter.api.Assertions.*;

import com.github.lamarios.newsku.TestConfig;
import com.github.lamarios.newsku.TestContainerTest;
import com.github.lamarios.newsku.persistence.entities.Feed;
import com.github.lamarios.newsku.persistence.repositories.FeedRepository;
import com.github.lamarios.newsku.services.UserService;
import com.sun.net.httpserver.HttpServer;
import java.io.ByteArrayInputStream;
import java.io.IOException;
import java.net.InetAddress;
import java.net.InetSocketAddress;
import java.util.UUID;
import javax.imageio.ImageIO;
import kong.unirest.core.Unirest;
import org.junit.jupiter.api.AfterEach;
import org.junit.jupiter.api.BeforeEach;
import org.junit.jupiter.api.Test;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.test.web.server.LocalServerPort;
import org.springframework.context.annotation.Import;

@Import(TestConfig.class)
public class ImageControllerTest extends TestContainerTest {
  @Autowired private FeedRepository feedRepository;
  @Autowired private UserService userService;
  @LocalServerPort private int port;

  private HttpServer imageServer;
  private byte[] photo;
  private String url;

  @BeforeEach
  public void setUp() throws IOException {
    try (var in = getClass().getResourceAsStream("/images/photo.jpg")) {
      photo = in.readAllBytes();
    }
    imageServer = HttpServer.create(new InetSocketAddress(InetAddress.getLoopbackAddress(), 0), 0);
    imageServer.createContext(
        "/photo.jpg",
        exchange -> {
          exchange.sendResponseHeaders(200, photo.length);
          try (var out = exchange.getResponseBody()) {
            out.write(photo);
          }
        });
    imageServer.start();

    Feed feed = new Feed();
    feed.setId(UUID.randomUUID().toString());
    feed.setName("feed");
    feed.setUrl("http://localhost/feed");
    feed.setImage("http://localhost:" + imageServer.getAddress().getPort() + "/photo.jpg");
    feed.setUser(userService.getCurrentUser());
    feed = feedRepository.save(feed);
    url = "http://localhost:" + port + "/images/feeds/" + feed.getId();
  }

  @AfterEach
  public void tearDown() {
    imageServer.stop(0);
  }

  @Test
  public void servesTheOriginalByDefault() {
    var response = Unirest.get(url).asBytes();
    assertEquals(200, response.getStatus());
    assertArrayEquals(photo, response.getBody());
  }

  @Test
  public void resizesWhenAskedTo() throws IOException {
    for (String query : new String[] {"?width=256", "?height=128", "?width=256&height=128"}) {
      var response = Unirest.get(url + query).asBytes();
      assertEquals(200, response.getStatus());
      var image = ImageIO.read(new ByteArrayInputStream(response.getBody()));
      assertEquals(256, image.getWidth(), query);
      assertEquals(128, image.getHeight(), query);
    }
  }

  @Test
  public void rejectsInvalidSizes() {
    assertEquals(400, Unirest.get(url + "?width=0").asEmpty().getStatus());
    assertEquals(400, Unirest.get(url + "?height=-1").asEmpty().getStatus());
  }
}
