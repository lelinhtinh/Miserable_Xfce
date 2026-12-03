from pathlib import Path

from Xlib import X, display, error

connection = display.Display()
root = connection.screen().root
pid_atom = connection.intern_atom('_NET_WM_PID')
wrappers = set()
for path in Path('/proc').glob('[0-9]*/cmdline'):
    try:
        if b'libpulseaudio-fixed.so' in path.read_bytes():
            wrappers.add(int(path.parent.name))
    except (FileNotFoundError, PermissionError, ProcessLookupError):
        pass

def visit(window):
    try:
        pid = window.get_full_property(pid_atom, X.AnyPropertyType)
        attrs = window.get_attributes()
        if pid and int(pid.value[0]) in wrappers and attrs.map_state == X.IsViewable:
            geometry = window.get_geometry()
            position = root.translate_coords(window, 0, 0)
            print(hex(window.id), position.x, position.y, geometry.width, geometry.height,
                  window.get_wm_name(), window.get_wm_class())
        for child in window.query_tree().children:
            visit(child)
    except error.XError:
        pass

visit(root)
