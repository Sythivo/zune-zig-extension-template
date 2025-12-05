const std = @import("std");
const luau = @import("luau");

const VM = luau.VM;

fn add(L: *VM.lua.State) !i32 {
    const a = try L.Zcheckvalue(f64, 1, null);
    const b = try L.Zcheckvalue(f64, 2, null);
    L.pushnumber(a + b);
    return 1;
}

fn setup(L: *VM.lua.State) !void {
    try L.Zpushvalue(.{ .add = add });
    try L.setglobal("math_ext");
}

export fn load(L: *VM.lua.State) u8 {
    setup(L) catch |err| std.debug.panic("{}", .{err});
    return 1;
}
