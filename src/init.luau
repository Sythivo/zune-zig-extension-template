--!strict
local fs = zune.fs;
local ffi = zune.ffi;

local env = getfenv();

local EXTNAME = "math_ext";

local BIN_LOCATION = zune.require.navigate("@self");
local EXTENSION_PATH = `{BIN_LOCATION}/{ffi.prefix}{EXTNAME}.{ffi.suffix}`;
assert(fs.stat(EXTENSION_PATH).kind == "file", `{EXTNAME} extension not found at path: {EXTENSION_PATH}`);

local extension = ffi.dlopen(EXTENSION_PATH, {
    load = {
        args = {ffi.types.pointer},
        returns = ffi.types.u8
    }
});

extension.load(ffi.getLuaState(false))

-- Here the extension loads a global value, returning that as the module.
-- This global is isolated, should not appear in other modules.
return env.math_ext :: {
    add: (number, number) -> number
}
