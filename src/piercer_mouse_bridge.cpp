// Piercer Mouse Bridge for VISE (GTA VI 1.0.2.1)
// Exposes real client-space mouse coordinates and clicks to any VISE Luau HUD
// via the official VISE ABI 1.3 host event bus ("piercer_mouse_mode" / "piercer_mouse").
//
// Author: Piercer | Framezero Development
// Discord: https://discord.gg/framezerodevelopment | Store: https://framezero.store

#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#include <vise.h>

#include <cstdio>
#include <cstring>

static struct {
    const vise_host_api_v1 *host;
    vise_handle_t tick;
    vise_handle_t sub_mode;
    bool active;
    bool prev_lmb;
    bool prev_rmb;
    DWORD pid;
} g_state = {};

static vise_str_view_t make_view(const char *text)
{
    vise_str_view_t v;
    v.data = text;
    v.len = text ? std::strlen(text) : 0u;
    return v;
}

static HWND find_game_window()
{
    HWND fg = GetForegroundWindow();
    if (!fg) return nullptr;
    DWORD wpid = 0;
    GetWindowThreadProcessId(fg, &wpid);
    if (wpid != g_state.pid) return nullptr;
    return fg;
}

static void VISE_CALL on_mouse_mode(void *user, vise_str_view_t name, vise_str_view_t payload)
{
    (void)user;
    (void)name;
    bool next = false;
    if (payload.data && payload.len > 0) {
        if (payload.data[0] == 't' || payload.data[0] == 'T' || payload.data[0] == '1') {
            next = true;
        }
    }
    g_state.active = next;
    if (!next) {
        g_state.prev_lmb = false;
        g_state.prev_rmb = false;
    }
}

static void VISE_CALL on_tick(void *user, double dt_seconds)
{
    (void)user;
    (void)dt_seconds;
    if (!g_state.host || !g_state.host->emit_event) return;
    if (!g_state.active) return;

    HWND hwnd = find_game_window();
    if (!hwnd) return;

    POINT pt = {};
    RECT rc = {};
    if (!GetCursorPos(&pt) || !ScreenToClient(hwnd, &pt) || !GetClientRect(hwnd, &rc)) {
        return;
    }

    int w = static_cast<int>(rc.right - rc.left);
    int h = static_cast<int>(rc.bottom - rc.top);
    if (w < 1 || h < 1) return;

    bool lmb = (GetAsyncKeyState(VK_LBUTTON) & 0x8000) != 0;
    bool rmb = (GetAsyncKeyState(VK_RBUTTON) & 0x8000) != 0;
    bool click = lmb && !g_state.prev_lmb;
    bool rclick = rmb && !g_state.prev_rmb;
    g_state.prev_lmb = lmb;
    g_state.prev_rmb = rmb;

    char json[192];
    int n = std::snprintf(
        json, sizeof(json),
        "{\"x\":%ld,\"y\":%ld,\"w\":%d,\"h\":%d,\"lmb\":%s,\"click\":%s,\"rclick\":%s}",
        pt.x, pt.y, w, h,
        lmb ? "true" : "false",
        click ? "true" : "false",
        rclick ? "true" : "false"
    );
    if (n <= 0 || static_cast<size_t>(n) >= sizeof(json)) return;

    vise_str_view_t payload = { json, static_cast<size_t>(n) };
    g_state.host->emit_event(
        g_state.host->ctx,
        make_view("piercer_mouse"),
        payload,
        VISE_EVENT_EMIT_EXCLUDE_SELF
    );
}

VISE_PLUGIN_ENTRY(const vise_host_api_v1 *host, vise_plugin_info_v1 *info)
{
    if (!vise_host_compatible(host)) return VISE_ERR_ABI_MISMATCH;
    if (!info || !host->log || !host->register_tick || !host->unregister_tick ||
        !host->subscribe_event || !host->unsubscribe_event || !host->emit_event) {
        return VISE_ERR_INVALID_ARG;
    }
    if (g_state.host) return VISE_ERR_ALREADY_REGISTERED;

    g_state.pid = GetCurrentProcessId();
    g_state.active = false;
    g_state.prev_lmb = false;
    g_state.prev_rmb = false;

    vise_status_t st = host->subscribe_event(
        host->ctx, make_view("piercer_mouse_mode"), on_mouse_mode, nullptr, &g_state.sub_mode);
    if (st != VISE_OK) return st;

    st = host->register_tick(host->ctx, on_tick, nullptr, &g_state.tick);
    if (st != VISE_OK) {
        host->unsubscribe_event(host->ctx, g_state.sub_mode);
        return st;
    }

    *info = vise_plugin_info_v1{
        sizeof(*info),
        VISE_ABI_MAJOR,
        VISE_ABI_MINOR,
        make_view("Piercer Mouse Bridge"),
        make_view("1.0.0"),
        make_view("Piercer / Framezero")
    };
    g_state.host = host;
    host->log(host->ctx, VISE_LOG_INFO,
        make_view("[Piercer Mouse Bridge] ready (events: piercer_mouse_mode -> piercer_mouse)"));
    return VISE_OK;
}

VISE_PLUGIN_SHUTDOWN(const vise_host_api_v1 *host)
{
    if (!g_state.host || host != g_state.host) return;
    g_state.active = false;
    host->unregister_tick(host->ctx, g_state.tick);
    host->unsubscribe_event(host->ctx, g_state.sub_mode);
    host->log(host->ctx, VISE_LOG_INFO, make_view("[Piercer Mouse Bridge] shutdown"));
    g_state.host = nullptr;
}
