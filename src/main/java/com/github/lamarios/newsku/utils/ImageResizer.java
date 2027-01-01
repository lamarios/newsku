package com.github.lamarios.newsku.utils;

import java.awt.image.BufferedImage;
import java.io.IOException;
import java.io.InputStream;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardCopyOption;
import java.util.concurrent.Semaphore;
import javax.imageio.ImageIO;
import javax.imageio.ImageReader;
import net.coobird.thumbnailator.Thumbnails;
import net.coobird.thumbnailator.util.exif.ExifFilterUtils;
import net.coobird.thumbnailator.util.exif.ExifUtils;
import net.coobird.thumbnailator.util.exif.Orientation;
import org.apache.logging.log4j.LogManager;
import org.apache.logging.log4j.Logger;
import org.springframework.stereotype.Component;

/**
 * Scales images down and keeps the result next to the original file.
 *
 * <p>Images are never enlarged or distorted. Anything that can't be resized safely (unreadable
 * formats, animations, huge images) is left as is.
 */
@Component
public class ImageResizer {
  /**
   * Requested sizes are rounded up to one of these. Images are served without authentication, so
   * this limits how many versions of an image can be generated and stored.
   */
  static final int[] SIZES = {128, 256, 512, 1024, 1600};

  /** A small file can decode to a huge image, above this we don't try */
  static final long MAX_PIXELS = 40_000_000;

  private static final double JPEG_QUALITY = 0.85;

  private final Logger log = LogManager.getLogger();

  /** Decoded images take a lot of memory, so only a few are processed at the same time */
  private final Semaphore permits = new Semaphore(2);

  public ImageResizer() {
    // makes sure the webp reader is found when running from the packaged jar
    ImageIO.scanForPlugins();
  }

  /**
   * @param width maximum width, or null for no limit
   * @param height maximum height, or null for no limit
   * @return the path of the resized image, or the original if it doesn't need to or can't be
   *     resized
   */
  public Path resize(Path original, Integer width, Integer height) {
    if (width == null && height == null) {
      return original;
    }

    int maxWidth = roundUp(width);
    int maxHeight = roundUp(height);
    Path resized =
        original.resolveSibling(original.getFileName() + "-" + maxWidth + "x" + maxHeight);
    if (Files.exists(resized)) {
      return resized;
    }

    permits.acquireUninterruptibly();
    try {
      // another request might have created it while we were waiting
      if (Files.exists(resized) || createResized(original, resized, maxWidth, maxHeight)) {
        return resized;
      }
    } catch (IOException | RuntimeException e) {
      log.warn("Couldn't resize {}, serving the original", original.getFileName(), e);
    } finally {
      permits.release();
    }
    return original;
  }

  /** 0 means no limit */
  private static int roundUp(Integer size) {
    if (size == null) {
      return 0;
    }
    for (int allowed : SIZES) {
      if (size <= allowed) {
        return allowed;
      }
    }
    return SIZES[SIZES.length - 1];
  }

  private boolean createResized(Path original, Path resized, int maxWidth, int maxHeight)
      throws IOException {
    BufferedImage image = readScaledDown(original, maxWidth, maxHeight);
    if (image == null) {
      return false;
    }

    Path tmp = Files.createTempFile(resized.getParent(), "resize", ".tmp");
    try {
      double scale = scale(image.getWidth(), image.getHeight(), maxWidth, maxHeight);
      boolean transparent = image.getColorModel().hasAlpha();
      try (var out = Files.newOutputStream(tmp)) {
        var builder =
            Thumbnails.of(image)
                .forceSize(
                    Math.max(1, (int) Math.round(image.getWidth() * scale)),
                    Math.max(1, (int) Math.round(image.getHeight() * scale)))
                .outputFormat(transparent ? "png" : "jpg");
        if (!transparent) {
          builder.outputQuality(JPEG_QUALITY);
        }
        builder.toOutputStream(out);
      }
      Files.move(tmp, resized, StandardCopyOption.REPLACE_EXISTING);
      return true;
    } finally {
      Files.deleteIfExists(tmp);
    }
  }

  /**
   * Reads an image upright, skipping pixels of large ones to save memory, so the result is
   * somewhere between the original and the target size. Returns null if it shouldn't be resized.
   */
  private BufferedImage readScaledDown(Path path, int maxWidth, int maxHeight) throws IOException {
    if (isAnimatedWebp(path)) {
      return null;
    }

    try (var input = ImageIO.createImageInputStream(path.toFile())) {
      var readers = ImageIO.getImageReaders(input);
      if (!readers.hasNext()) {
        return null;
      }

      ImageReader reader = readers.next();
      try {
        // gifs are mostly used for animations, which would be lost
        if (reader.getFormatName().equalsIgnoreCase("gif")) {
          return null;
        }

        reader.setInput(input);
        int width = reader.getWidth(0);
        int height = reader.getHeight(0);
        if ((long) width * height > MAX_PIXELS) {
          return null;
        }

        // photos can be stored sideways, with the rotation in their metadata which we don't write
        // back
        // Only the jpeg reader supports the metadata lookup, others throw.
        Orientation orientation =
            reader.getFormatName().equalsIgnoreCase("jpeg")
                ? ExifUtils.getExifOrientation(reader, 0)
                : null;
        boolean sideways =
            switch (orientation) {
              case LEFT_TOP, RIGHT_TOP, RIGHT_BOTTOM, LEFT_BOTTOM -> true;
              case null, default -> false;
            };

        double scale =
            sideways
                ? scale(height, width, maxWidth, maxHeight)
                : scale(width, height, maxWidth, maxHeight);
        if (scale >= 1) {
          return null;
        }

        // keeps at least twice the target size so the final resize stays smooth
        int subsampling = Math.max(1, (int) (1 / scale / 2));
        var param = reader.getDefaultReadParam();
        param.setSourceSubsampling(subsampling, subsampling, 0, 0);
        BufferedImage image = reader.read(0, param);

        return orientation == null
            ? image
            : ExifFilterUtils.getFilterForOrientation(orientation).apply(image);
      } finally {
        reader.dispose();
      }
    }
  }

  private static double scale(int width, int height, int maxWidth, int maxHeight) {
    double scale = 1;
    if (maxWidth > 0) {
      scale = Math.min(scale, (double) maxWidth / width);
    }
    if (maxHeight > 0) {
      scale = Math.min(scale, (double) maxHeight / height);
    }
    return scale;
  }

  /** Checks the animation flag of the extended webp header */
  private static boolean isAnimatedWebp(Path path) throws IOException {
    try (InputStream in = Files.newInputStream(path)) {
      byte[] header = in.readNBytes(21);
      return header.length == 21
          && new String(header, 8, 8, StandardCharsets.US_ASCII).equals("WEBPVP8X")
          && (header[20] & 0x02) != 0;
    }
  }
}
