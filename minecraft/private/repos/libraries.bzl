load("//minecraft/private/repos:integrity.bzl", "sha1_to_integrity")

_BUILD_CONTENT = """\
load("@rules_java//java:java_import.bzl", "java_import")

java_import(
    name = "libraries",
    jars = glob(["jars/**/*.jar"]),
    visibility = ["//visibility:public"],
)
"""

def _extract_libraries(manifest):
    # type: (dict) -> list[dict]
    artifacts = []
    for lib in manifest.get("libraries", []):
        artifact = (lib.get("downloads") or {}).get("artifact")
        if artifact:
            artifacts.append(artifact)
    return artifacts

def _download_libraries(repository_ctx, artifacts):
    # type: (repository_ctx, list[dict]) -> None
    pending = [
        repository_ctx.download(
            url = artifact["url"],
            output = "jars/" + artifact["path"],
            integrity = sha1_to_integrity(artifact["sha1"]),
            block = False,
        )
        for artifact in artifacts
    ]
    for download in pending:
        download.wait()

def _minecraft_libraries_repo_impl(repository_ctx):
    # type: (repository_ctx) -> None
    manifest = json.decode(repository_ctx.read(repository_ctx.attr.manifest))
    artifacts = _extract_libraries(manifest)
    _download_libraries(repository_ctx, artifacts)
    repository_ctx.file("BUILD.bazel", content = _BUILD_CONTENT, executable = False)

minecraft_libraries_repo = repository_rule(
    implementation = _minecraft_libraries_repo_impl,
    attrs = {
        "manifest": attr.label(
            allow_single_file = [".json"],
            mandatory = True,
        ),
    },
)
