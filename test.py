"""Exercise the shipped Lua with an isolated fake engine and a real Lua VM."""
import ctypes as C
from pathlib import Path
from tempfile import TemporaryDirectory
from build import source,ROOT
import os
with TemporaryDirectory() as tmp:
    os.chdir(tmp)
    Path('init.lua').write_bytes(source())
    lib=C.CDLL('liblua5.4.so.0')
    lib.luaL_newstate.restype=C.c_void_p
    L=C.c_void_p(lib.luaL_newstate())
    lib.luaL_openlibs(L)
    lib.lua_tolstring.restype=C.c_char_p
    try:
        if lib.luaL_loadfilex(L,bytes(ROOT/'tests/runtime.lua'),None) or lib.lua_pcallk(L,0,0,0,0,None):
            raise SystemExit(lib.lua_tolstring(L,-1,None))
    finally:lib.lua_close(L)
