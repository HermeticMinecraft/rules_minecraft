load("@bazel_skylib//lib:partial.bzl", "partial")
load("@bazel_skylib//lib:unittest.bzl", "asserts", "unittest")
load(
    "//minecraft/private/repos:integrity.bzl",
    "hex_to_base64",
    "sha1_to_integrity",
)

def _hex_to_base64_test_impl(ctx):
    # type: (ctx) -> list
    env = unittest.begin(ctx)
    asserts.equals(env, "", hex_to_base64(""))
    asserts.equals(env, "Zg==", hex_to_base64("66"))
    asserts.equals(env, "Zm8=", hex_to_base64("666f"))
    asserts.equals(env, "Zm9v", hex_to_base64("666f6f"))
    asserts.equals(env, "Zm9v", hex_to_base64("666F6F"))
    return unittest.end(env)

_hex_to_base64_test = unittest.make(_hex_to_base64_test_impl)

def _sha1_to_integrity_test_impl(ctx):
    # type: (ctx) -> list
    env = unittest.begin(ctx)
    asserts.equals(
        env,
        "sha1-2jmj7l5rSw0yVb/vlWAYkK/YBwk=",
        sha1_to_integrity("da39a3ee5e6b4b0d3255bfef95601890afd80709"),
    )
    return unittest.end(env)

_sha1_to_integrity_test = unittest.make(_sha1_to_integrity_test_impl)

def integrity_test_suite(name):
    # type: (string) -> None
    unittest.suite(
        name,
        partial.make(_hex_to_base64_test, size = "small"),
        partial.make(_sha1_to_integrity_test, size = "small"),
    )
