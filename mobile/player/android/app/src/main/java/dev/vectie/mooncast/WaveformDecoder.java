package dev.vectie.mooncast;

import android.content.Context;
import android.media.AudioFormat;
import android.media.MediaCodec;
import android.media.MediaExtractor;
import android.media.MediaFormat;
import android.net.Uri;
import android.os.SystemClock;
import java.io.IOException;
import java.nio.ByteBuffer;
import java.nio.ByteOrder;

final class WaveformDecoder {
  private static final int BINS = 144;

  private WaveformDecoder() {}

  static byte[] decode(Context context, Uri source, int durationMs) throws IOException, InterruptedException {
    if (durationMs <= 0) {
      return new byte[0];
    }
    MediaExtractor extractor = new MediaExtractor();
    MediaCodec codec = null;
    try {
      extractor.setDataSource(context, source, null);
      MediaFormat format = null;
      for (int track = 0; track < extractor.getTrackCount(); track++) {
        MediaFormat candidate = extractor.getTrackFormat(track);
        String mime = candidate.getString(MediaFormat.KEY_MIME);
        if (mime != null && mime.startsWith("audio/")) {
          format = candidate;
          extractor.selectTrack(track);
          break;
        }
      }
      if (format == null) {
        return new byte[0];
      }
      codec = MediaCodec.createDecoderByType(format.getString(MediaFormat.KEY_MIME));
      codec.configure(format, null, null, 0);
      codec.start();

      float[] maxima = new float[BINS];
      long durationUs = durationMs * 1000L;
      long deadline = SystemClock.elapsedRealtime() + 7000;
      int rate = format.getInteger(MediaFormat.KEY_SAMPLE_RATE);
      int channels = format.getInteger(MediaFormat.KEY_CHANNEL_COUNT);
      int encoding = AudioFormat.ENCODING_PCM_16BIT;
      boolean inputFinished = false;
      var info = new MediaCodec.BufferInfo();
      while (SystemClock.elapsedRealtime() < deadline) {
        if (Thread.interrupted()) {
          throw new InterruptedException();
        }
        if (!inputFinished) {
          int input = codec.dequeueInputBuffer(5000);
          if (input >= 0) {
            ByteBuffer chunk = codec.getInputBuffer(input);
            int size = extractor.readSampleData(chunk, 0);
            if (size < 0) {
              codec.queueInputBuffer(input, 0, 0, 0, MediaCodec.BUFFER_FLAG_END_OF_STREAM);
              inputFinished = true;
            } else {
              codec.queueInputBuffer(input, 0, size, extractor.getSampleTime(), 0);
              extractor.advance();
            }
          }
        }
        int output = codec.dequeueOutputBuffer(info, 5000);
        if (output == MediaCodec.INFO_OUTPUT_FORMAT_CHANGED) {
          MediaFormat pcm = codec.getOutputFormat();
          rate = pcm.getInteger(MediaFormat.KEY_SAMPLE_RATE);
          channels = pcm.getInteger(MediaFormat.KEY_CHANNEL_COUNT);
          if (pcm.containsKey(MediaFormat.KEY_PCM_ENCODING)) {
            encoding = pcm.getInteger(MediaFormat.KEY_PCM_ENCODING);
          }
        } else if (output >= 0) {
          ByteBuffer chunk = codec.getOutputBuffer(output);
          if (chunk != null && info.size > 0) {
            collect(chunk, info, channels, rate, encoding, durationUs, maxima);
          }
          codec.releaseOutputBuffer(output, false);
          if ((info.flags & MediaCodec.BUFFER_FLAG_END_OF_STREAM) != 0) {
            return encode(maxima);
          }
        }
      }
      throw new IOException("Waveform decoding exceeded its time budget");
    } finally {
      try {
        if (codec != null) {
          codec.release();
        }
      } finally {
        extractor.release();
      }
    }
  }

  private static void collect(ByteBuffer data, MediaCodec.BufferInfo info, int channels,
      int rate, int encoding, long durationUs, float[] maxima) throws IOException {
    if (channels <= 0 || rate <= 0 ||
        (encoding != AudioFormat.ENCODING_PCM_FLOAT && encoding != AudioFormat.ENCODING_PCM_16BIT)) {
      throw new IOException("Unsupported waveform PCM format");
    }
    int sampleSize = encoding == AudioFormat.ENCODING_PCM_FLOAT ? 4 : 2;
    data.order(ByteOrder.nativeOrder());
    data.position(info.offset);
    int frames = info.size / sampleSize / channels;
    for (int frame = 0; frame < frames; frame++) {
      long timeUs = Math.max(0, info.presentationTimeUs + frame * 1_000_000L / rate);
      int bin = (int) Math.min(BINS - 1, timeUs * BINS / durationUs);
      float max = maxima[bin];
      for (int channel = 0; channel < channels; channel++) {
        float sample = sampleSize == 4 ? data.getFloat() : data.getShort() / 32768f;
        max = Math.max(max, Math.abs(sample));
      }
      maxima[bin] = max;
    }
  }

  private static byte[] encode(float[] maxima) {
    float peak = .12f;
    for (float value : maxima) {
      peak = Math.max(peak, value);
    }
    byte[] bytes = new byte[BINS];
    for (int i = 0; i < BINS; i++) {
      bytes[i] = (byte) Math.round(255f * maxima[i] / peak);
    }
    return bytes;
  }
}
