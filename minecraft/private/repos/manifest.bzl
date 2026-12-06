load("//minecraft/private/repos:integrity.bzl", "sha1_to_integrity")

_BUILD_TEMPLATE = """\
load("@rules_minecraft//minecraft/private:version.bzl", "minecraft_version")

exports_files(["version.json"], visibility = ["//visibility:public"])

minecraft_version(
    name = "version",
    id = {id},
    manifest = ":version.json",
    main_class = {main_class},
    asset_index = {asset_index},
    min_java_version = {min_java_version},
    visibility = ["//visibility:public"],
)
"""

def _minecraft_manifest_repo_impl(repository_ctx):
    # type: (repository_ctx) -> None
    repository_ctx.download(
        url = repository_ctx.attr.url,
        output = "version.json",
        integrity = sha1_to_integrity(repository_ctx.attr.sha1),
    )
    manifest = json.decode(repository_ctx.read("version.json"))
    version_id = manifest.get("id", "")
    main_class = manifest.get("mainClass", "")
    asset_index = (manifest.get("assetIndex") or {}).get("id", "")
    min_java_version = (manifest.get("javaVersion") or {}).get("majorVersion") or 8

    repository_ctx.file(
        "BUILD.bazel",
        content = _BUILD_TEMPLATE.format(
            id = repr(version_id),
            main_class = repr(main_class),
            asset_index = repr(asset_index),
            min_java_version = min_java_version,
        ),
        executable = False,
    )

minecraft_manifest_repo = repository_rule(
    implementation = _minecraft_manifest_repo_impl,
    attrs = {
        "url": attr.string(mandatory = True),
        "sha1": attr.string(mandatory = True),
    },
)
