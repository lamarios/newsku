package com.github.lamarios.newsku.utils;

import static org.junit.jupiter.api.Assertions.*;

import java.awt.Color;
import java.awt.image.BufferedImage;
import java.io.IOException;
import java.nio.file.Files;
import java.nio.file.Path;
import java.util.Arrays;
import javax.imageio.ImageIO;
import org.junit.jupiter.api.Test;
import org.junit.jupiter.api.io.TempDir;
import org.junit.jupiter.params.ParameterizedTest;
import org.junit.jupiter.params.provider.ValueSource;

public class ImageResizerTest {
  private final ImageResizer resizer = new ImageResizer();

  @TempDir Path dir;

  private Path fixture(String name) throws IOException {
    Path path = dir.resolve("image");
    try (var in = getClass().getResourceAsStream("/images/" + name)) {
      Files.copy(in, path);
    }
    return path;
  }

  private static void assertSize(int width, int height, Path path) throws IOException {
    BufferedImage image = ImageIO.read(path.toFile());
    assertEquals(width, image.getWidth());
    assertEquals(height, image.getHeight());
  }

  @ParameterizedTest
  @ValueSource(strings = {"photo.jpg", "photo.webp", "transparent.webp"})
  public void scalesDownKeepingTheAspectRatio(String name) throws IOException {
    Path original = fixture(name);

    assertSize(256, 128, resizer.resize(original, 256, null));
    assertSize(256, 128, resizer.resize(original, null, 128));
    // the most restrictive side wins
    assertSize(256, 128, resizer.resize(original, 512, 128));
  }

  @Test
  public void roundsUpToAnAllowedSizeAndReusesIt() throws IOException {
    Path original = fixture("photo.jpg");

    Path resized = resizer.resize(original, 129, null);
    assertSize(256, 128, resized);
    assertEquals(resized, resizer.resize(original, 200, null));
    try (var files = Files.list(dir)) {
      assertEquals(2, files.count());
    }
  }

  @Test
  public void keepsTransparency() throws IOException {
    Path resized = resizer.resize(fixture("transparent.webp"), 128, null);

    assertSize(128, 64, resized);
    int alpha = new Color(ImageIO.read(resized.toFile()).getRGB(10, 10), true).getAlpha();
    assertEquals(128, alpha, 2);
  }

  @Test
  public void appliesTheExifRotation() throws IOException {
    // stored as 800x400 with red on top, displayed as 400x800 with red on the right
    Path resized = resizer.resize(fixture("sideways.jpg"), 128, null);

    assertSize(128, 256, resized);
    BufferedImage image = ImageIO.read(resized.toFile());
    assertTrue(new Color(image.getRGB(120, 128)).getRed() > 200);
    assertTrue(new Color(image.getRGB(8, 128)).getBlue() > 200);
  }

  @Test
  public void servesTheOriginalWhenNotResizing() throws IOException {
    Path original = fixture("photo.jpg");

    assertEquals(original, resizer.resize(original, null, null));
    // never enlarged
    assertEquals(original, resizer.resize(original, 1000, null));
  }

  @ParameterizedTest
  @ValueSource(strings = {"animated.gif", "animated.webp"})
  public void leavesAnimationsUntouched(String name) throws IOException {
    Path original = fixture(name);
    assertEquals(original, resizer.resize(original, 128, null));
  }

  @Test
  public void servesTheOriginalWhenItCannotBeRead() throws IOException {
    Path svg = Files.writeString(dir.resolve("svg"), "<svg xmlns='http://www.w3.org/2000/svg'/>");
    assertEquals(svg, resizer.resize(svg, 128, null));

    // valid header, truncated data
    byte[] photo = Files.readAllBytes(fixture("photo.webp"));
    Path broken = Files.write(dir.resolve("broken"), Arrays.copyOf(photo, 40));
    assertEquals(broken, resizer.resize(broken, 128, null));
    try (var files = Files.list(dir)) {
      assertTrue(files.noneMatch(f -> f.toString().endsWith(".tmp")));
    }
  }
}
