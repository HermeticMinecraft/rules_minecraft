load("//minecraft/private/repos:integrity.bzl", "sha1_to_integrity")
load("//minecraft/private/repos:naming.bzl", "LIBRARY_PLATFORMS")

_SUPPORTED_OSES = ("linux", "osx", "windows")

_BUILD_CONTENT = """\
load("@rules_java//java:java_import.bzl", "java_import")

java_import(
    name = "libraries",
    jars = glob(["jars/**/*.jar"], allow_empty = True),
    visibility = ["//visibility:public"],
)
"""

def _rule_matches_os(rule, os_name):
    # type: (dict, string) -> bool
    rule_os = (rule.get("os") or {}).get("name")
    return rule_os == None or rule_os == os_name

def is_library_allowed(rules, os_name):
    # type: (list[dict], string) -> bool
    if not rules:
        return True

    allowed = False
    for rule in rules:
        if _rule_matches_os(rule, os_name):
            allowed = rule["action"] == "allow"
    return allowed

def matches_library_platform(rules, platform):
    # type: (list[dict], string) -> bool
    allowed_everywhere = all([is_library_allowed(rules, os_name) for os_name in _SUPPORTED_OSES])
    if platform == "common":
        return allowed_everywhere
    return not allowed_everywhere and is_library_allowed(rules, platform)

def _extract_libraries(manifest, platform):
    # type: (dict, string) -> list[dict]
    artifacts = []
    for lib in manifest.get("libraries", []):
        rules = lib.get("rules") or []
        if not matches_library_platform(rules, platform):
            continue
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
    artifacts = _extract_libraries(manifest, repository_ctx.attr.platform)
    _download_libraries(repository_ctx, artifacts)
    repository_ctx.file("BUILD.bazel", content = _BUILD_CONTENT, executable = False)

minecraft_libraries_repo = repository_rule(
    implementation = _minecraft_libraries_repo_impl,
    attrs = {
        "manifest": attr.label(
            allow_single_file = [".json"],
            mandatory = True,
        ),
        "platform": attr.string(
            mandatory = True,
            values = list(LIBRARY_PLATFORMS),
        ),
    },
)
