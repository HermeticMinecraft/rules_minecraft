load(
    "//minecraft/private/repos:naming.bzl",
    "DOWNLOAD_ARTIFACTS",
    "LIBRARY_PLATFORMS",
    "assets_repo_name",
    "download_repo_name",
    "libraries_repo_name",
    "manifest_repo_name",
)

def _version_substitutions(version):
    # type: (string) -> dict[string, string]
    subs = {
        "{version}": version,
        "{manifest_repo}": manifest_repo_name(version),
        "{assets_repo}": assets_repo_name(version),
    }
    for key in DOWNLOAD_ARTIFACTS:
        subs["{" + key + "_repo}"] = download_repo_name(version, key)
    for platform in LIBRARY_PLATFORMS:
        subs["{libraries_" + platform + "_repo}"] = libraries_repo_name(version, platform)
    return subs

def _minecraft_hub_repo_impl(repository_ctx):
    # type: (repository_ctx) -> None
    for version in repository_ctx.attr.versions:
        repository_ctx.template(
            "{}/BUILD.bazel".format(version),
            repository_ctx.attr._version_build_tpl,
            substitutions = _version_substitutions(version),
            executable = False,
        )
    repository_ctx.file("BUILD.bazel", content = "", executable = False)

minecraft_hub_repo = repository_rule(
    implementation = _minecraft_hub_repo_impl,
    attrs = {
        "versions": attr.string_list(mandatory = True),
        "_version_build_tpl": attr.label(
            default = Label("//minecraft/private/repos:BUILD.version.bazel"),
            allow_single_file = True,
        ),
    },
)
