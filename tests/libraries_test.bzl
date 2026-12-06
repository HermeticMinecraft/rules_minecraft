load("@bazel_skylib//lib:partial.bzl", "partial")
load("@bazel_skylib//lib:unittest.bzl", "asserts", "unittest")
load(
    "//minecraft/private/repos:libraries.bzl",
    "is_library_allowed",
    "matches_library_platform",
)

def _no_rules_test_impl(ctx):
    # type: (ctx) -> list
    env = unittest.begin(ctx)
    asserts.true(env, matches_library_platform([], "common"))
    asserts.false(env, matches_library_platform([], "linux"))
    asserts.false(env, matches_library_platform([], "osx"))
    asserts.false(env, matches_library_platform([], "windows"))
    return unittest.end(env)

_no_rules_test = unittest.make(_no_rules_test_impl)

def _os_allow_test_impl(ctx):
    # type: (ctx) -> list
    env = unittest.begin(ctx)
    rules = [{"action": "allow", "os": {"name": "osx"}}]
    asserts.false(env, matches_library_platform(rules, "common"))
    asserts.false(env, matches_library_platform(rules, "linux"))
    asserts.true(env, matches_library_platform(rules, "osx"))
    asserts.false(env, matches_library_platform(rules, "windows"))
    return unittest.end(env)

_os_allow_test = unittest.make(_os_allow_test_impl)

def _allow_all_disallow_os_test_impl(ctx):
    # type: (ctx) -> list
    env = unittest.begin(ctx)
    rules = [
        {"action": "allow"},
        {"action": "disallow", "os": {"name": "osx"}},
    ]
    asserts.true(env, is_library_allowed(rules, "linux"))
    asserts.false(env, is_library_allowed(rules, "osx"))
    asserts.true(env, is_library_allowed(rules, "windows"))
    asserts.false(env, matches_library_platform(rules, "common"))
    asserts.true(env, matches_library_platform(rules, "linux"))
    asserts.false(env, matches_library_platform(rules, "osx"))
    asserts.true(env, matches_library_platform(rules, "windows"))
    return unittest.end(env)

_allow_all_disallow_os_test = unittest.make(_allow_all_disallow_os_test_impl)

def libraries_test_suite(name):
    # type: (string) -> None
    unittest.suite(
        name,
        partial.make(_no_rules_test, size = "small"),
        partial.make(_os_allow_test, size = "small"),
        partial.make(_allow_all_disallow_os_test, size = "small"),
    )
