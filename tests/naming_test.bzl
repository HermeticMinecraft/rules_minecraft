load("@bazel_skylib//lib:unittest.bzl", "asserts", "unittest")
load("//minecraft/private/repos:naming.bzl", "manifest_repo_name", "sanitize_version")

def _sanitize_version_test_impl(ctx):
    # type: (ctx) -> list
    env = unittest.begin(ctx)
    asserts.equals(env, "1_21_1", sanitize_version("1.21.1"))
    asserts.equals(env, "1_21_1_rc1", sanitize_version("1.21.1-rc1"))
    asserts.equals(env, "24w33a", sanitize_version("24w33a"))
    return unittest.end(env)

_sanitize_version_test = unittest.make(_sanitize_version_test_impl)

def _manifest_repo_name_test_impl(ctx):
    # type: (ctx) -> list
    env = unittest.begin(ctx)
    asserts.equals(env, "minecraft_1_21_1_manifest", manifest_repo_name("1.21.1"))
    return unittest.end(env)

_manifest_repo_name_test = unittest.make(_manifest_repo_name_test_impl)

def naming_test_suite(name):
    # type: (string) -> None
    unittest.suite(
        name,
        _sanitize_version_test,
        _manifest_repo_name_test,
    )
