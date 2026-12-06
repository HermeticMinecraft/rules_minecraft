load("@bazel_skylib//lib:partial.bzl", "partial")
load("@bazel_skylib//lib:unittest.bzl", "asserts", "unittest")
load("//minecraft/private/repos:assets.bzl", "extract_asset_hashes")

def _extract_asset_hashes_test_impl(ctx):
    # type: (ctx) -> list
    env = unittest.begin(ctx)
    asset_index = {
        "objects": {
            "a.ogg": {"hash": "aa11", "size": 10},
            "b.ogg": {"hash": "bb22", "size": 20},
            "c.ogg": {"hash": "aa11", "size": 10},
        },
    }
    asserts.equals(env, ["aa11", "bb22"], extract_asset_hashes(asset_index))
    asserts.equals(env, [], extract_asset_hashes({}))
    return unittest.end(env)

_extract_asset_hashes_test = unittest.make(_extract_asset_hashes_test_impl)

def assets_test_suite(name):
    # type: (string) -> None
    unittest.suite(
        name,
        partial.make(_extract_asset_hashes_test, size = "small"),
    )
