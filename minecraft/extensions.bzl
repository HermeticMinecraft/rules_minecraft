load("//minecraft/private/repos:assets.bzl", "minecraft_assets_repo")
load("//minecraft/private/repos:download.bzl", "minecraft_download_repo")
load("//minecraft/private/repos:hub.bzl", "minecraft_hub_repo")
load("//minecraft/private/repos:libraries.bzl", "minecraft_libraries_repo")
load("//minecraft/private/repos:manifest.bzl", "minecraft_manifest_repo")
load(
    "//minecraft/private/repos:naming.bzl",
    "DOWNLOAD_ARTIFACTS",
    "LIBRARY_PLATFORMS",
    "assets_repo_name",
    "download_repo_name",
    "libraries_repo_name",
    "manifest_repo_name",
)

MINECRAFT_VERSION_MANIFEST = "https://piston-meta.mojang.com/mc/game/version_manifest_v2.json"

_game = tag_class(
    attrs = {
        "version": attr.string(mandatory = True),
    },
)

def _fetch_version_manifest(module_ctx):
    # type: (module_ctx) -> dict[string, dict]
    module_ctx.download(
        url = MINECRAFT_VERSION_MANIFEST,
        output = "manifest.json",
    )
    manifest = json.decode(module_ctx.read("manifest.json"))
    return {v["id"]: v for v in manifest["versions"]}

def _select_versions(versions_by_id, requested_versions):
    # type: (dict[string, dict], dict[string, None]) -> dict[string, dict]
    selected = {}
    for ver in requested_versions:
        if ver not in versions_by_id:
            fail("Unknown Minecraft version: {}".format(ver))
        selected[ver] = versions_by_id[ver]
    return selected

def _minecraft_module_impl(module_ctx):
    # type: (module_ctx) -> None
    versions_by_id = _fetch_version_manifest(module_ctx)

    requested_versions = {
        tag.version: None
        for module in module_ctx.modules
        for tag in module.tags.game
    }

    selected_versions = _select_versions(versions_by_id, requested_versions)

    for version, info in selected_versions.items():
        manifest_repo = manifest_repo_name(version)
        minecraft_manifest_repo(
            name = manifest_repo,
            url = info["url"],
            sha1 = info["sha1"],
        )
        manifest_label = "@{}//:version.json".format(manifest_repo)
        for key, filename in DOWNLOAD_ARTIFACTS.items():
            minecraft_download_repo(
                name = download_repo_name(version, key),
                manifest = manifest_label,
                download_key = key,
                output = filename,
            )
        for platform in LIBRARY_PLATFORMS:
            minecraft_libraries_repo(
                name = libraries_repo_name(version, platform),
                manifest = manifest_label,
                platform = platform,
            )
        minecraft_assets_repo(
            name = assets_repo_name(version),
            manifest = manifest_label,
        )

    minecraft_hub_repo(
        name = "minecraft",
        versions = selected_versions.keys(),
    )

minecraft = module_extension(
    implementation = _minecraft_module_impl,
    tag_classes = {"game": _game},
)
