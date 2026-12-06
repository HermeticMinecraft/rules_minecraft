load("//minecraft/private/repos:integrity.bzl", "sha1_to_integrity")

_BUILD_TEMPLATE = """\
exports_files([{output}], visibility = ["//visibility:public"])
"""

def download_all(repository_ctx, entries):
    # type: (repository_ctx, list[dict]) -> None
    pending = [
        repository_ctx.download(
            url = entry["url"],
            output = entry["output"],
            integrity = sha1_to_integrity(entry["sha1"]),
            block = False,
        )
        for entry in entries
    ]
    for download in pending:
        download.wait()

def _minecraft_download_repo_impl(repository_ctx):
    # type: (repository_ctx) -> None
    manifest = json.decode(repository_ctx.read(repository_ctx.attr.manifest))
    downloads = manifest.get("downloads") or {}
    download_key = repository_ctx.attr.download_key

    if download_key not in downloads:
        fail("Minecraft version {} does not provide download '{}'".format(
            manifest.get("id", "unknown"),
            download_key,
        ))

    download = downloads[download_key]
    repository_ctx.download(
        url = download["url"],
        output = repository_ctx.attr.output,
        integrity = sha1_to_integrity(download["sha1"]),
    )
    repository_ctx.file(
        "BUILD.bazel",
        content = _BUILD_TEMPLATE.format(output = repr(repository_ctx.attr.output)),
        executable = False,
    )

minecraft_download_repo = repository_rule(
    implementation = _minecraft_download_repo_impl,
    attrs = {
        "manifest": attr.label(
            allow_single_file = [".json"],
            mandatory = True,
        ),
        "download_key": attr.string(mandatory = True),
        "output": attr.string(mandatory = True),
    },
)
