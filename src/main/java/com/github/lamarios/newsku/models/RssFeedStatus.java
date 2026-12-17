package com.github.lamarios.newsku.models;

/**
 * Whether the user's RSS feed is enabled, and the key to append to the feed URL as {@code ?key=}
 * when it is
 */
public record RssFeedStatus(boolean enabled, String key) {}
