load("//minecraft:providers.bzl", "MinecraftVersionInfo")

def _minecraft_version_impl(ctx):
    # type: (ctx) -> list
    return [
        DefaultInfo(files = depset([ctx.file.manifest])),
        MinecraftVersionInfo(
            id = ctx.attr.id,
            manifest = ctx.file.manifest,
            main_class = ctx.attr.main_class,
            asset_index = ctx.attr.asset_index,
            min_java_version = ctx.attr.min_java_version,
        ),
    ]

minecraft_version = rule(
    implementation = _minecraft_version_impl,
    attrs = {
        "id": attr.string(mandatory = True),
        "manifest": attr.label(
            allow_single_file = [".json"],
            mandatory = True,
        ),
        "main_class": attr.string(mandatory = True),
        "asset_index": attr.string(default = ""),
        "min_java_version": attr.int(default = 8),
    },
    provides = [MinecraftVersionInfo],
)
