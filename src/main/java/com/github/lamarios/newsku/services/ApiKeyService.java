package com.github.lamarios.newsku.services;

import com.github.lamarios.newsku.errors.NewskuUserException;
import com.github.lamarios.newsku.models.ApiKeyType;
import com.github.lamarios.newsku.models.CreatedApiKey;
import com.github.lamarios.newsku.models.RssFeedStatus;
import com.github.lamarios.newsku.persistence.entities.ApiKey;
import com.github.lamarios.newsku.persistence.entities.User;
import com.github.lamarios.newsku.persistence.repositories.ApiKeyRepository;
import java.nio.charset.StandardCharsets;
import java.security.SecureRandom;
import java.util.Base64;
import java.util.HexFormat;
import java.util.List;
import java.util.Optional;
import java.util.UUID;
import javax.crypto.Mac;
import javax.crypto.spec.SecretKeySpec;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class ApiKeyService {
  public static final String KEY_PREFIX = "nsk_";
  public static final String RSS_KEY_PREFIX = KEY_PREFIX + "rss_";
  public static final String RSS_KEY_NAME = "RSS feed";
  private static final int KEY_BYTES = 32;
  private static final String HASH_ALGORITHM = "HmacSHA256";

  private final ApiKeyRepository apiKeyRepository;
  private final UserService userService;
  private final SecretKeySpec hashKey;
  private final SecureRandom random = new SecureRandom();

  @Autowired
  public ApiKeyService(
      ApiKeyRepository apiKeyRepository, UserService userService, @Value("${SALT}") String salt) {
    this.apiKeyRepository = apiKeyRepository;
    this.userService = userService;
    this.hashKey = new SecretKeySpec(salt.getBytes(StandardCharsets.UTF_8), HASH_ALGORITHM);
  }

  @Transactional
  public CreatedApiKey createApiKey(String name, Long expiresAt) throws NewskuUserException {
    if (name == null || name.isBlank()) {
      throw new NewskuUserException("API key name is empty");
    }

    if (expiresAt != null && expiresAt <= System.currentTimeMillis()) {
      throw new NewskuUserException("API key expiry date must be in the future");
    }

    String key = generateKey(KEY_PREFIX);
    ApiKey apiKey = newKey(userService.getCurrentUser(), name.trim(), key, ApiKeyType.standard);
    apiKey.setExpiresAt(expiresAt);

    apiKeyRepository.save(apiKey);

    return new CreatedApiKey(apiKey, key);
  }

  @Transactional(readOnly = true)
  public RssFeedStatus getRssFeedStatus() {
    return apiKeyRepository
        .findFirstByUserAndType(userService.getCurrentUser(), ApiKeyType.rss)
        .map(k -> new RssFeedStatus(true, k.getPlainKey()))
        .orElse(new RssFeedStatus(false, null));
  }

  /**
   * Enables the user's RSS feed by creating its key. If the feed is already enabled, its key is
   * replaced, so the previous feed URL stops working.
   */
  @Transactional
  public RssFeedStatus enableRssFeed() {
    User user = userService.getCurrentUser();
    apiKeyRepository.deleteByUserAndType(user, ApiKeyType.rss);

    String key = generateKey(RSS_KEY_PREFIX);
    ApiKey apiKey = newKey(user, RSS_KEY_NAME, key, ApiKeyType.rss);
    // the key is in the feed URL anyway, keeping it lets the app show the URL again
    apiKey.setPlainKey(key);
    apiKeyRepository.save(apiKey);

    return new RssFeedStatus(true, key);
  }

  /** Disables the user's RSS feed by deleting its key */
  @Transactional
  public RssFeedStatus disableRssFeed() {
    apiKeyRepository.deleteByUserAndType(userService.getCurrentUser(), ApiKeyType.rss);
    return new RssFeedStatus(false, null);
  }

  private String generateKey(String prefix) {
    byte[] bytes = new byte[KEY_BYTES];
    random.nextBytes(bytes);
    return prefix + Base64.getUrlEncoder().withoutPadding().encodeToString(bytes);
  }

  private ApiKey newKey(User user, String name, String key, ApiKeyType type) {
    ApiKey apiKey = new ApiKey();
    apiKey.setId(UUID.randomUUID().toString());
    apiKey.setUser(user);
    apiKey.setName(name);
    apiKey.setKeyHash(hash(key));
    apiKey.setTimeCreated(System.currentTimeMillis());
    apiKey.setType(type);
    return apiKey;
  }

  @Transactional(readOnly = true)
  public List<ApiKey> getApiKeys() {
    User user = userService.getCurrentUser();
    return apiKeyRepository.getAllByUser(user, Sort.by(Sort.Direction.DESC, "timeCreated"));
  }

  @Transactional
  public boolean deleteApiKey(String id) throws NewskuUserException {
    User user = userService.getCurrentUser();

    ApiKey apiKey = apiKeyRepository.getApiKeyByIdAndUser(id, user);
    if (apiKey != null && apiKey.getType() == ApiKeyType.rss) {
      throw new NewskuUserException(
          "The RSS feed key can't be deleted, disable the RSS feed instead");
    } else if (apiKey != null) {
      apiKeyRepository.delete(apiKey);
      return true;
    } else {
      return false;
    }
  }

  /** Same as {@link #getUserFromKey(String, ApiKeyType)} for a standard key */
  @Transactional
  public Optional<User> getUserFromKey(String key) {
    return getUserFromKey(key, ApiKeyType.standard);
  }

  /**
   * Finds the owner of a plain API key, if the key exists with the given type and hasn't expired.
   * Also marks the key as used.
   */
  @Transactional
  public Optional<User> getUserFromKey(String key, ApiKeyType type) {
    if (key == null || key.isBlank()) {
      return Optional.empty();
    }

    var apiKey =
        apiKeyRepository.findByKeyHashAndType(hash(key.trim()), type).filter(k -> !k.isExpired());

    apiKey.ifPresent(k -> apiKeyRepository.updateLastUsed(k.getId(), System.currentTimeMillis()));

    return apiKey.map(ApiKey::getUser);
  }

  private String hash(String key) {
    try {
      Mac mac = Mac.getInstance(HASH_ALGORITHM);
      mac.init(hashKey);
      return HexFormat.of().formatHex(mac.doFinal(key.getBytes(StandardCharsets.UTF_8)));
    } catch (Exception e) {
      throw new IllegalStateException("Couldn't hash API key", e);
    }
  }
}
