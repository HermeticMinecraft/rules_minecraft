load("//minecraft/private/repos:naming.bzl", "manifest_repo_name")

_VERSION_BUILD_TEMPLATE = """\
alias(
    name = "manifest",
    actual = "@{manifest_repo}//:version.json",
    visibility = ["//visibility:public"],
)
"""

def _minecraft_hub_repo_impl(repository_ctx):
    # type: (repository_ctx) -> None
    for version in repository_ctx.attr.versions:
        repository_ctx.file(
            "{}/BUILD.bazel".format(version),
            content = _VERSION_BUILD_TEMPLATE.format(
                manifest_repo = manifest_repo_name(version),
            ),
            executable = False,
        )
    repository_ctx.file("BUILD.bazel", content = "", executable = False)

minecraft_hub_repo = repository_rule(
    implementation = _minecraft_hub_repo_impl,
    attrs = {
        "versions": attr.string_list(mandatory = True),
    },
)
