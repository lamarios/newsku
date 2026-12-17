package com.github.lamarios.newsku.models;

public enum ApiKeyType {
  /** Created by the user, accepted in the Authorization header on the whole API */
  standard,
  /**
   * Managed by the app when the user enables the RSS feed. Read only: only accepted as a query
   * parameter on the RSS feed endpoint. Can't be deleted directly, disabling the feed removes it.
   */
  rss
}
