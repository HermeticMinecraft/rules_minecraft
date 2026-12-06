load("@bazel_skylib//lib:unittest.bzl", "analysistest", "asserts")
load("//minecraft:defs.bzl", "MinecraftVersionInfo")

def _version_info_test_impl(ctx):
    # type: (ctx) -> list
    env = analysistest.begin(ctx)
    target = analysistest.target_under_test(env)

    asserts.true(env, MinecraftVersionInfo in target)
    info = target[MinecraftVersionInfo]
    asserts.equals(env, "1.21.1", info.id)
    asserts.equals(env, "net.minecraft.client.main.Main", info.main_class)
    asserts.equals(env, "17", info.asset_index)
    asserts.equals(env, 21, info.min_java_version)
    asserts.equals(env, "version.json", info.manifest.basename)

    return analysistest.end(env)

version_info_test = analysistest.make(_version_info_test_impl)
