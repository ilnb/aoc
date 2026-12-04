const std = @import("std");

pub fn build(b: *std.Build) !void {
    b.graph.poisonCache();

    const target = b.standardTargetOptions(.{});
    const optimize = b.option(
        std.builtin.OptimizeMode,
        "optimize",
        "Optimization mode",
    ) orelse .fast;

    const io = b.graph.io;
    const arena = b.graph.arena;
    const global_step = b.getInstallStep();

    const cwd = try std.Io.Dir.cwd().openDir(io, b.root.root_dir.path orelse ".", .{ .iterate = true });
    defer cwd.close(io);

    var itr = cwd.iterate();
    while (try itr.next(io)) |e| {
        if (e.kind != .directory) continue;
        if (!std.mem.startsWith(u8, e.name, "Day")) continue;

        const edir = try cwd.openDir(io, e.name, .{ .iterate = true });
        defer edir.close(io);

        var main_files: std.ArrayList([]u8) = .empty;

        var eitr = edir.iterate();
        while (try eitr.next(io)) |f| {
            if (f.kind != .file) continue;
            if (!std.mem.endsWith(u8, f.name, ".zig")) continue;
            if (try hasMainFn(arena, io, edir, f.name)) {
                try main_files.append(arena, try arena.dupe(u8, f.name));
            }
        }

        if (main_files.items.len == 0) continue;

        const num = try std.fmt.parseInt(u8, e.name[std.mem.findLast(u8, e.name, " ").? + 1 ..], 10);
        const multiple = main_files.items.len > 1;

        for (main_files.items) |fname| {
            const stem = fname[0..std.mem.findLast(u8, fname, ".").?];
            const suf = if (multiple)
                b.fmt("{d}-{s}", .{ num, stem })
            else
                b.fmt("{d}", .{num});

            const exe = b.addExecutable(.{
                .name = b.fmt("bin-{s}", .{suf}),
                .root_module = b.createModule(.{
                    .root_source_file = b.path(b.fmt("{s}/{s}", .{ e.name, fname })),
                    .target = target,
                    .optimize = optimize,
                }),
            });

            const install_exe = b.addInstallArtifact(exe, .{});
            global_step.dependOn(&install_exe.step);

            const build_step = b.step(b.fmt("bin-{s}", .{suf}), b.fmt("Build {s}", .{suf}));
            build_step.dependOn(&install_exe.step);

            const run_step = b.step(b.fmt("run-{s}", .{suf}), b.fmt("Run {s}", .{suf}));
            const run_cmd = b.addRunArtifact(exe);
            run_cmd.setCwd(b.path(e.name));
            run_step.dependOn(&run_cmd.step);
            run_cmd.step.dependOn(&install_exe.step);
            run_cmd.addPassthruArgs();
        }
    }
}

fn hasMainFn(
    alloc: std.mem.Allocator,
    io: std.Io,
    dir: std.Io.Dir,
    sub_path: []const u8,
) !bool {
    const source = try dir.readFileAllocOptions(
        io,
        sub_path,
        alloc,
        .limited(10 * 1024 * 1024),
        .@"1",
        0,
    );
    defer alloc.free(source);

    var ast = try std.zig.Ast.parse(alloc, source, .{});
    defer ast.deinit(alloc);

    for (ast.rootDecls()) |decl_idx| {
        var buf: [1]std.zig.Ast.Node.Index = undefined;
        const fn_proto = ast.fullFnProto(&buf, decl_idx) orelse continue;

        if (fn_proto.visib_token) |visib_tok| {
            if (ast.tokens.items(.tag)[visib_tok] != .keyword_pub) continue;
        } else {
            continue;
        }

        if (fn_proto.name_token) |name_tok| {
            const name = ast.tokenSlice(name_tok);
            if (std.mem.eql(u8, name, "main")) {
                return true;
            }
        }
    }

    return false;
}
