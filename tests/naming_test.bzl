load("@bazel_skylib//lib:partial.bzl", "partial")
load("@bazel_skylib//lib:unittest.bzl", "asserts", "unittest")
load("//minecraft/private/repos:naming.bzl", "sanitize_version")

def _sanitize_version_test_impl(ctx):
    # type: (ctx) -> list
    env = unittest.begin(ctx)
    asserts.equals(env, "1_21_1", sanitize_version("1.21.1"))
    asserts.equals(env, "1_21_1_rc1", sanitize_version("1.21.1-rc1"))
    asserts.equals(env, "24w33a", sanitize_version("24w33a"))
    asserts.equals(env, "1_21_pre1", sanitize_version("1.21-pre1"))
    return unittest.end(env)

_sanitize_version_test = unittest.make(_sanitize_version_test_impl)

def naming_test_suite(name):
    # type: (string) -> None
    unittest.suite(
        name,
        partial.make(_sanitize_version_test, size = "small"),
    )
