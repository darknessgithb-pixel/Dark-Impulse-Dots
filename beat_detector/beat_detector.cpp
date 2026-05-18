/**
 * Dark Impulse Beat Detector
 * Beat detector para Dark Impulse (GPL-3.0)
 * Detecta beats via aubio + pipewire y los emite por stdout
 *
 * Compilar:
 *   g++ -std=c++17 -O2 \
 *     -I/usr/include/pipewire-0.3 \
 *     -I/usr/include/spa-0.2 \
 *     -I/usr/include/aubio \
 *     -o beat_detector beat_detector.cpp \
 *     -lpipewire-0.3 -laubio
 *
 * Uso: ./beat_detector
 * Salida por stdout: "beat <intensidad 0.0-1.0>\n" en cada beat
 */

#include <pipewire/pipewire.h>
#include <aubio/aubio.h>
#include <spa/param/audio/format-utils.h>
#include <cstdio>
#include <cstring>
#include <cmath>
#include <memory>

static constexpr uint32_t SAMPLE_RATE   = 44100;
static constexpr uint32_t HOP_SIZE      = 512;
static constexpr uint32_t WIN_SIZE      = 1024;
static constexpr float    ONSET_THRESH  = 0.3f;

struct BeatState {
    struct pw_main_loop  *loop    = nullptr;
    struct pw_stream     *stream  = nullptr;
    aubio_onset_t        *onset   = nullptr;
    aubio_tempo_t        *tempo   = nullptr;
    fvec_t               *in_buf  = nullptr;
    fvec_t               *out_buf = nullptr;
    uint32_t              buf_pos = 0;
    float                 buf[HOP_SIZE];
};

static void on_process(void *userdata) {
    auto *state = static_cast<BeatState*>(userdata);
    struct pw_buffer *b = pw_stream_dequeue_buffer(state->stream);
    if (!b) return;

    auto *buf  = b->buffer;
    auto *data = static_cast<float*>(buf->datas[0].data);
    uint32_t n  = buf->datas[0].chunk->size / sizeof(float);

    for (uint32_t i = 0; i < n; i++) {
        state->buf[state->buf_pos++] = data[i];
        if (state->buf_pos >= HOP_SIZE) {
            // Copiar al buffer de aubio
            for (uint32_t j = 0; j < HOP_SIZE; j++)
                state->in_buf->data[j] = state->buf[j];

            // Detectar onset (beat)
            aubio_onset_do(state->onset, state->in_buf, state->out_buf);
            if (state->out_buf->data[0] > ONSET_THRESH) {
                float intensity = fminf(state->out_buf->data[0], 1.0f);
                printf("beat %.3f\n", intensity);
                fflush(stdout);
            }
            state->buf_pos = 0;
        }
    }

    pw_stream_queue_buffer(state->stream, b);
}

static const struct pw_stream_events stream_events = {
    .version = PW_VERSION_STREAM_EVENTS,
    .process = on_process,
};

int main(int argc, char *argv[]) {
    pw_init(&argc, &argv);

    BeatState state;
    state.in_buf  = new_fvec(HOP_SIZE);
    state.out_buf = new_fvec(1);
    state.onset   = new_aubio_onset("default", WIN_SIZE, HOP_SIZE, SAMPLE_RATE);
    state.tempo   = new_aubio_tempo("default", WIN_SIZE, HOP_SIZE, SAMPLE_RATE);

    aubio_onset_set_threshold(state.onset, ONSET_THRESH);

    state.loop = pw_main_loop_new(nullptr);

    uint8_t buffer[1024];
    struct pw_properties *props = pw_properties_new(
        PW_KEY_MEDIA_TYPE,     "Audio",
        PW_KEY_MEDIA_CATEGORY, "Capture",
        PW_KEY_MEDIA_ROLE,     "Music",
        nullptr
    );

    state.stream = pw_stream_new_simple(
        pw_main_loop_get_loop(state.loop),
        "dark-impulse-beat",
        props,
        &stream_events,
        &state
    );

    const struct spa_pod *params[1];
    struct spa_pod_builder b = SPA_POD_BUILDER_INIT(buffer, sizeof(buffer));
    params[0] = spa_format_audio_raw_build(&b, SPA_PARAM_EnumFormat,
        &SPA_AUDIO_INFO_RAW_INIT(
            .format   = SPA_AUDIO_FORMAT_F32,
            .channels = 1,
            .rate     = SAMPLE_RATE
        ));

    pw_stream_connect(state.stream,
        PW_DIRECTION_INPUT,
        PW_ID_ANY,
        static_cast<pw_stream_flags>(
            PW_STREAM_FLAG_AUTOCONNECT |
            PW_STREAM_FLAG_MAP_BUFFERS
        ),
        params, 1
    );

    pw_main_loop_run(state.loop);

    // Cleanup
    pw_stream_destroy(state.stream);
    pw_main_loop_destroy(state.loop);
    del_aubio_onset(state.onset);
    del_aubio_tempo(state.tempo);
    del_fvec(state.in_buf);
    del_fvec(state.out_buf);
    pw_deinit();

    return 0;
}
