#include "video_player.h"

#include <gst/app/gstappsink.h>
#include <gst/pbutils/pbutils.h>
#include <gst/video/video.h>

#include <cstring>
#include <map>
#include <memory>
#include <string>
#include <vector>

namespace {

// Only the render thread reads or replaces the pixel buffer. The streaming
// thread puts the latest frame in appsink and asks Flutter to draw it.
struct VideoTexture {
  FlPixelBufferTexture parent;
  GstAppSink* sink;
  guint8* pixels;
  gsize capacity;
  guint32 width;
  guint32 height;
};
using VideoTextureClass = FlPixelBufferTextureClass;
G_DEFINE_TYPE(VideoTexture, video_texture, fl_pixel_buffer_texture_get_type())

gboolean copy_pixels(FlPixelBufferTexture* texture, const uint8_t** buffer,
                     uint32_t* width, uint32_t* height, GError**) {
  auto* self = reinterpret_cast<VideoTexture*>(texture);
  GstSample* sample = gst_app_sink_try_pull_sample(self->sink, 0);
  if (!sample) {
    sample = gst_app_sink_try_pull_preroll(self->sink, 0);
  }
  if (sample) {
    GstVideoInfo info;
    GstVideoFrame frame;
    if (gst_video_info_from_caps(&info, gst_sample_get_caps(sample)) &&
        gst_video_frame_map(&frame, &info, gst_sample_get_buffer(sample),
                            GST_MAP_READ)) {
      self->width = GST_VIDEO_FRAME_WIDTH(&frame);
      self->height = GST_VIDEO_FRAME_HEIGHT(&frame);
      const gsize row_bytes = static_cast<gsize>(self->width) * 4;
      const gsize size = row_bytes * self->height;
      if (size > self->capacity) {
        self->pixels = static_cast<guint8*>(g_realloc(self->pixels, size));
        self->capacity = size;
      }
      const auto* row =
          static_cast<const guint8*>(GST_VIDEO_FRAME_PLANE_DATA(&frame, 0));
      const auto stride = GST_VIDEO_FRAME_PLANE_STRIDE(&frame, 0);
      for (guint32 y = 0; y < self->height; ++y) {
        std::memcpy(self->pixels + y * row_bytes, row, row_bytes);
        row += stride;
      }
      gst_video_frame_unmap(&frame);
    }
    gst_sample_unref(sample);
  }
  // Flutter can ask for the texture after caps are known and before the
  // decoder has queued the first frame.
  static const uint8_t black[] = {0, 0, 0, 255};
  *buffer = self->pixels ? self->pixels : black;
  *width = self->pixels ? self->width : 1;
  *height = self->pixels ? self->height : 1;
  return TRUE;
}

void video_texture_finalize(GObject* object) {
  auto* self = reinterpret_cast<VideoTexture*>(object);
  g_clear_pointer(&self->sink, gst_object_unref);
  g_free(self->pixels);
  G_OBJECT_CLASS(video_texture_parent_class)->finalize(object);
}

void video_texture_class_init(VideoTextureClass* klass) {
  klass->copy_pixels = copy_pixels;
  G_OBJECT_CLASS(klass)->finalize = video_texture_finalize;
}

void video_texture_init(VideoTexture*) {}

struct Player {
  FlTextureRegistrar* registrar;
  GstElement* pipeline = nullptr;
  VideoTexture* texture = nullptr;
  guint bus_watch = 0;
  bool registered = false;
  bool failed = false;
  // GStreamer lacked an element for this video (a demuxer or a decoder):
  // the app then says what to install instead of only "cannot play".
  bool missing_plugin = false;
  std::vector<std::string> missing;
  bool ended = false;
  bool buffering = false;
  bool playing = false;
  bool looping = false;
  double rate = 1.0;

  explicit Player(FlTextureRegistrar* registrar) : registrar(registrar) {}

  ~Player() {
    if (bus_watch) g_source_remove(bus_watch);
    if (pipeline) {
      // Stop streaming callbacks before unregistering the Flutter texture.
      gst_element_set_state(pipeline, GST_STATE_NULL);
      gst_object_unref(pipeline);
    }
    if (registered) {
      fl_texture_registrar_unregister_texture(registrar, FL_TEXTURE(texture));
    }
    g_clear_object(&texture);
  }

  int64_t position() const {
    gint64 time = 0;
    gst_element_query_position(pipeline, GST_FORMAT_TIME, &time);
    return time > 0 ? time / GST_MSECOND : 0;
  }

  void seek(int64_t milliseconds) {
    gst_element_seek(pipeline, rate, GST_FORMAT_TIME,
                     static_cast<GstSeekFlags>(GST_SEEK_FLAG_FLUSH |
                                               GST_SEEK_FLAG_ACCURATE),
                     GST_SEEK_TYPE_SET, milliseconds * GST_MSECOND,
                     GST_SEEK_TYPE_NONE, GST_CLOCK_TIME_NONE);
  }

  void update_state() {
    gst_element_set_state(
        pipeline, playing && !buffering ? GST_STATE_PLAYING : GST_STATE_PAUSED);
  }

  static GstFlowReturn frame_ready(GstAppSink*, Player* self) {
    fl_texture_registrar_mark_texture_frame_available(
        self->registrar, FL_TEXTURE(self->texture));
    return GST_FLOW_OK;
  }

  static gboolean on_message(GstBus*, GstMessage* message, gpointer data) {
    auto* self = static_cast<Player*>(data);
    switch (GST_MESSAGE_TYPE(message)) {
      case GST_MESSAGE_ERROR: {
        GError* error = nullptr;
        gst_message_parse_error(message, &error, nullptr);
        if (error &&
            (g_error_matches(error, GST_CORE_ERROR,
                             GST_CORE_ERROR_MISSING_PLUGIN) ||
             g_error_matches(error, GST_STREAM_ERROR,
                             GST_STREAM_ERROR_CODEC_NOT_FOUND))) {
          self->missing_plugin = true;
        }
        g_clear_error(&error);
        self->failed = true;
        break;
      }
      case GST_MESSAGE_ELEMENT:
        if (gst_is_missing_plugin_message(message)) {
          self->missing_plugin = true;
          gchar* description =
              gst_missing_plugin_message_get_description(message);
          if (description) {
            std::string text(description);
            bool known = false;
            for (const auto& m : self->missing) known = known || m == text;
            if (!known) self->missing.push_back(text);
            g_free(description);
          }
        }
        break;
      case GST_MESSAGE_EOS:
        if (self->looping) {
          self->seek(0);
        } else {
          self->ended = true;
        }
        break;
      case GST_MESSAGE_BUFFERING: {
        gint percent = 100;
        gst_message_parse_buffering(message, &percent);
        const bool buffering = percent < 100;
        if (buffering != self->buffering) {
          self->buffering = buffering;
          if (self->playing) self->update_state();
        }
        break;
      }
      default:
        break;
    }
    return G_SOURCE_CONTINUE;
  }

  bool open(const char* uri) {
    if (!gst_init_check(nullptr, nullptr, nullptr)) return false;
    // For the names of missing plugins (see on_message).
    gst_pb_utils_init();
    // The stream-aware bin supports adaptive HLS as well as direct files.
    pipeline = gst_element_factory_make("playbin3", nullptr);
    GstElement* sink = gst_element_factory_make("appsink", nullptr);
    if (!pipeline || !sink) {
      if (sink) gst_object_unref(sink);
      return false;
    }

    texture = reinterpret_cast<VideoTexture*>(
        g_object_new(video_texture_get_type(), nullptr));
    texture->sink = GST_APP_SINK(gst_object_ref_sink(sink));
    registered =
        fl_texture_registrar_register_texture(registrar, FL_TEXTURE(texture));
    if (!registered) return false;

    GstCaps* caps = gst_caps_from_string("video/x-raw,format=RGBA");
    g_object_set(sink, "caps", caps, "emit-signals", TRUE, "max-buffers", 1u,
                 "drop", TRUE, "wait-on-eos", FALSE, nullptr);
    gst_caps_unref(caps);
    g_signal_connect(sink, "new-sample", G_CALLBACK(frame_ready), this);
    g_signal_connect(sink, "new-preroll", G_CALLBACK(frame_ready), this);
    g_object_set(pipeline, "uri", uri, "video-sink", sink, nullptr);
    GstBus* bus = gst_element_get_bus(pipeline);
    bus_watch = gst_bus_add_watch(bus, on_message, this);
    gst_object_unref(bus);
    failed = gst_element_set_state(pipeline, GST_STATE_PAUSED) ==
             GST_STATE_CHANGE_FAILURE;
    return true;
  }

  FlValue* status() const {
    gint64 duration = 0;
    gst_element_query_duration(pipeline, GST_FORMAT_TIME, &duration);
    gint width = 0;
    gint height = 0;
    GstPad* pad = gst_element_get_static_pad(GST_ELEMENT(texture->sink), "sink");
    GstCaps* caps = gst_pad_get_current_caps(pad);
    if (caps) {
      const GstStructure* format = gst_caps_get_structure(caps, 0);
      gst_structure_get_int(format, "width", &width);
      gst_structure_get_int(format, "height", &height);
      gst_caps_unref(caps);
    }
    gst_object_unref(pad);

    FlValue* result = fl_value_new_map();
    fl_value_set_string_take(result, "width", fl_value_new_int(width));
    fl_value_set_string_take(result, "height", fl_value_new_int(height));
    fl_value_set_string_take(
        result, "duration",
        fl_value_new_int(duration > 0 ? duration / GST_MSECOND : 0));
    fl_value_set_string_take(result, "failed", fl_value_new_bool(failed));
    fl_value_set_string_take(result, "missingPlugin",
                             fl_value_new_bool(missing_plugin));
    FlValue* names = fl_value_new_list();
    for (const auto& m : missing) {
      fl_value_append_take(names, fl_value_new_string(m.c_str()));
    }
    fl_value_set_string_take(result, "missing", names);
    fl_value_set_string_take(result, "ended", fl_value_new_bool(ended));
    fl_value_set_string_take(result, "buffering", fl_value_new_bool(buffering));
    return result;
  }
};

struct VideoPlayers {
  FlTextureRegistrar* registrar;
  std::map<int64_t, std::unique_ptr<Player>> players;

  ~VideoPlayers() {
    players.clear();
    g_object_unref(registrar);
  }
};

FlMethodResponse* handle_call(VideoPlayers* videos, FlMethodCall* call) {
  const char* method = fl_method_call_get_name(call);
  FlValue* args = fl_method_call_get_args(call);
  if (std::strcmp(method, "init") == 0) {
    videos->players.clear();
    return FL_METHOD_RESPONSE(fl_method_success_response_new(nullptr));
  }
  if (std::strcmp(method, "rescan") == 0) {
    // After the reader installed plugins: look for them again, so "Prøv
    // igen" works without restarting the app.
    if (gst_init_check(nullptr, nullptr, nullptr)) gst_update_registry();
    return FL_METHOD_RESPONSE(fl_method_success_response_new(nullptr));
  }
  if (std::strcmp(method, "create") == 0) {
    auto player = std::make_unique<Player>(videos->registrar);
    const char* uri = fl_value_get_string(args);
    if (!player->open(uri)) {
      // No playbin3 or appsink: GStreamer's base plugins are missing.
      return FL_METHOD_RESPONSE(fl_method_error_response_new(
          "gstreamerMissing", "GStreamer could not open the video.", nullptr));
    }
    const int64_t id = fl_texture_get_id(FL_TEXTURE(player->texture));
    videos->players.emplace(id, std::move(player));
    g_autoptr(FlValue) result = fl_value_new_int(id);
    return FL_METHOD_RESPONSE(fl_method_success_response_new(result));
  }

  const int64_t id = fl_value_get_int(fl_value_lookup_string(args, "id"));
  const auto it = videos->players.find(id);
  if (it == videos->players.end()) {
    return FL_METHOD_RESPONSE(fl_method_success_response_new(nullptr));
  }
  Player& player = *it->second;
  FlValue* value = fl_value_lookup_string(args, "value");
  g_autoptr(FlValue) result = nullptr;
  if (std::strcmp(method, "status") == 0) {
    result = player.status();
  } else if (std::strcmp(method, "position") == 0) {
    result = fl_value_new_int(player.position());
  } else if (std::strcmp(method, "play") == 0) {
    player.ended = false;
    player.playing = true;
    player.update_state();
  } else if (std::strcmp(method, "pause") == 0) {
    player.playing = false;
    player.update_state();
  } else if (std::strcmp(method, "seek") == 0) {
    player.seek(fl_value_get_int(value));
  } else if (std::strcmp(method, "loop") == 0) {
    player.looping = fl_value_get_bool(value);
  } else if (std::strcmp(method, "volume") == 0) {
    g_object_set(player.pipeline, "volume", fl_value_get_float(value), nullptr);
  } else if (std::strcmp(method, "rate") == 0) {
    const double rate = fl_value_get_float(value);
    if (rate != player.rate) {
      player.rate = rate;
      player.seek(player.position());
    }
  } else if (std::strcmp(method, "dispose") == 0) {
    videos->players.erase(it);
  } else {
    return FL_METHOD_RESPONSE(fl_method_not_implemented_response_new());
  }
  return FL_METHOD_RESPONSE(fl_method_success_response_new(result));
}

void on_method_call(FlMethodChannel*, FlMethodCall* call, gpointer data) {
  g_autoptr(FlMethodResponse) response =
      handle_call(static_cast<VideoPlayers*>(data), call);
  fl_method_call_respond(call, response, nullptr);
}

}  // namespace

void register_video_player(FlEngine* engine) {
  auto* registrar = fl_engine_get_texture_registrar(engine);
  auto* videos =
      new VideoPlayers{FL_TEXTURE_REGISTRAR(g_object_ref(registrar)), {}};
  g_autoptr(FlStandardMethodCodec) codec = fl_standard_method_codec_new();
  g_autoptr(FlMethodChannel) channel = fl_method_channel_new(
      fl_engine_get_binary_messenger(engine), "priota/linux_video",
      FL_METHOD_CODEC(codec));
  fl_method_channel_set_method_call_handler(
      channel, on_method_call, videos,
      [](gpointer data) { delete static_cast<VideoPlayers*>(data); });
}
