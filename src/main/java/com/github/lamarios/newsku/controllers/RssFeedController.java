package com.github.lamarios.newsku.controllers;

import com.github.lamarios.newsku.models.RssFeedStatus;
import com.github.lamarios.newsku.services.ApiKeyService;
import com.github.lamarios.newsku.services.RssFeedService;
import com.github.lamarios.newsku.services.UserService;
import io.swagger.v3.oas.annotations.Operation;
import io.swagger.v3.oas.annotations.security.SecurityRequirement;
import io.swagger.v3.oas.annotations.tags.Tag;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.context.request.WebRequest;
import org.springframework.web.servlet.support.ServletUriComponentsBuilder;

@RestController
@RequestMapping(RssFeedController.RSS_PATH)
@Tag(name = "RSS feed")
public class RssFeedController {
  public static final String RSS_PATH = "/api/rss";

  /** Query parameter holding the RSS key, as RSS readers can't send an Authorization header */
  public static final String KEY_PARAM = "key";

  private static final MediaType RSS_MEDIA_TYPE =
      MediaType.parseMediaType("application/rss+xml;charset=UTF-8");

  private final RssFeedService rssFeedService;
  private final ApiKeyService apiKeyService;
  private final UserService userService;
  private final boolean demoMode;

  @Autowired
  public RssFeedController(
      RssFeedService rssFeedService,
      ApiKeyService apiKeyService,
      UserService userService,
      @Value("${DEMO_MODE:0}") boolean demoMode) {
    this.rssFeedService = rssFeedService;
    this.apiKeyService = apiKeyService;
    this.userService = userService;
    this.demoMode = demoMode;
  }

  @GetMapping
  @Operation(
      description =
          "RSS feed of the user's most recent items above their minimum importance, from all"
              + " their feeds. Authenticated with the RSS feed key in the key query parameter")
  public ResponseEntity<String> getFeed(
      @RequestParam(value = "limit", defaultValue = "" + RssFeedService.DEFAULT_LIMIT) int limit,
      WebRequest request) {
    var feed = rssFeedService.getFeed(limit);

    if (request.checkNotModified(feed.etag())) {
      return null;
    }

    String link = ServletUriComponentsBuilder.fromCurrentContextPath().toUriString();
    return ResponseEntity.ok()
        .contentType(RSS_MEDIA_TYPE)
        .eTag(feed.etag())
        .body(rssFeedService.toXml(feed.items(), link));
  }

  @GetMapping("/settings")
  @SecurityRequirement(name = "bearerAuth")
  public RssFeedStatus getStatus() {
    userService.requireLoginSession();
    return apiKeyService.getRssFeedStatus();
  }

  @PutMapping("/settings")
  @SecurityRequirement(name = "bearerAuth")
  @Operation(
      description =
          "Enables the RSS feed. If it is already enabled, its key is replaced and the previous"
              + " feed URL stops working")
  public RssFeedStatus enable() {
    if (demoMode) {
      throw new AccessDeniedException("App in demoMode");
    }
    userService.requireLoginSession();
    return apiKeyService.enableRssFeed();
  }

  @DeleteMapping("/settings")
  @SecurityRequirement(name = "bearerAuth")
  @Operation(description = "Disables the RSS feed, its URL stops working")
  public RssFeedStatus disable() {
    if (demoMode) {
      throw new AccessDeniedException("App in demoMode");
    }
    userService.requireLoginSession();
    return apiKeyService.disableRssFeed();
  }
}
