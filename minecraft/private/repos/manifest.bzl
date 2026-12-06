load("//minecraft/private/repos:integrity.bzl", "sha1_to_integrity")

_BUILD_TEMPLATE = """\
exports_files(["version.json"], visibility = ["//visibility:public"])
"""

def _minecraft_manifest_repo_impl(repository_ctx):
    # type: (repository_ctx) -> None
    repository_ctx.download(
        url = repository_ctx.attr.url,
        output = "version.json",
        integrity = sha1_to_integrity(repository_ctx.attr.sha1),
    )
    repository_ctx.file(
        "BUILD.bazel",
        content = _BUILD_TEMPLATE,
        executable = False,
    )

minecraft_manifest_repo = repository_rule(
    implementation = _minecraft_manifest_repo_impl,
    attrs = {
        "url": attr.string(mandatory = True),
        "sha1": attr.string(mandatory = True),
    },
)
