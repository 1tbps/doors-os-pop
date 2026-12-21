#!/usr/bin/env python3
# Doors OS: diagnóstico do ' + c (ç ou ć) na biblioteca de teclado dos programas Wayland (xkbcommon).
#   curl -sL https://raw.githubusercontent.com/1tbps/doors-os-pop/claude/project-thread-tkq4gs/scripts/diagnostico/cedilha.py | python3
import ctypes, os
x = ctypes.CDLL("libxkbcommon.so.0")
x.xkb_context_new.restype = ctypes.c_void_p
x.xkb_compose_table_new_from_locale.restype = ctypes.c_void_p
x.xkb_compose_table_new_from_locale.argtypes = [ctypes.c_void_p, ctypes.c_char_p, ctypes.c_int]
x.xkb_compose_state_new.restype = ctypes.c_void_p
x.xkb_compose_state_new.argtypes = [ctypes.c_void_p, ctypes.c_int]
x.xkb_compose_state_feed.argtypes = [ctypes.c_void_p, ctypes.c_uint32]
x.xkb_compose_state_get_utf8.argtypes = [ctypes.c_void_p, ctypes.c_char_p, ctypes.c_size_t]
print("libxkbcommon:", os.path.realpath("/usr/lib/x86_64-linux-gnu/libxkbcommon.so.0"))
for v in ("XCOMPOSEFILE", "XDG_CONFIG_HOME", "LC_ALL", "LC_CTYPE", "LANG"):
    print(f"{v}={os.environ.get(v, '')}")
print("~/.config/XCompose existe:", os.path.exists(os.path.expanduser("~/.config/XCompose")))
ctx = x.xkb_context_new(0)
loc = os.environ.get("LC_ALL") or os.environ.get("LC_CTYPE") or os.environ.get("LANG") or "C"
for l in (loc, "C"):
    t = x.xkb_compose_table_new_from_locale(ctx, l.encode(), 0)
    if not t:
        print(l, "-> a tabela não abriu"); continue
    s = x.xkb_compose_state_new(t, 0)
    x.xkb_compose_state_feed(s, 0xfe51); x.xkb_compose_state_feed(s, 0x63)  # dead_acute, c
    b = ctypes.create_string_buffer(16); x.xkb_compose_state_get_utf8(s, b, 16)
    print(f"' + c com {l}:", b.value.decode() or "(nada)")
