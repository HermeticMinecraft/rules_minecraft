load("//minecraft/private/repos:download.bzl", "download_all")
load("//minecraft/private/repos:integrity.bzl", "sha1_to_integrity")

_RESOURCES_URL = "https://resources.download.minecraft.net/{prefix}/{hash}"

_BUILD_CONTENT = """\
filegroup(
    name = "assets",
    srcs = glob([
        "indexes/*.json",
        "objects/**",
    ]),
    visibility = ["//visibility:public"],
)
"""

def extract_asset_hashes(asset_index):
    # type: (dict) -> list[string]
    unique = {
        obj["hash"]: None
        for obj in (asset_index.get("objects") or {}).values()
    }
    return unique.keys()

def _minecraft_assets_repo_impl(repository_ctx):
    # type: (repository_ctx) -> None
    manifest = json.decode(repository_ctx.read(repository_ctx.attr.manifest))
    asset_index_info = manifest.get("assetIndex")
    if not asset_index_info:
        fail("Minecraft version {} does not provide an assetIndex".format(
            manifest.get("id", "unknown"),
        ))

    index_path = "indexes/{}.json".format(asset_index_info["id"])
    repository_ctx.download(
        url = asset_index_info["url"],
        output = index_path,
        integrity = sha1_to_integrity(asset_index_info["sha1"]),
    )

    asset_index = json.decode(repository_ctx.read(index_path))
    entries = [
        {
            "url": _RESOURCES_URL.format(prefix = digest[:2], hash = digest),
            "output": "objects/{}/{}".format(digest[:2], digest),
            "sha1": digest,
        }
        for digest in extract_asset_hashes(asset_index)
    ]
    download_all(repository_ctx, entries)
    repository_ctx.file("BUILD.bazel", content = _BUILD_CONTENT, executable = False)

minecraft_assets_repo = repository_rule(
    implementation = _minecraft_assets_repo_impl,
    attrs = {
        "manifest": attr.label(
            allow_single_file = [".json"],
            mandatory = True,
        ),
    },
)
