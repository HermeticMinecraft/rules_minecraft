load("@bazel_skylib//lib:unittest.bzl", "asserts", "unittest")

def _manifest_target_test_impl(ctx):
    # type: (ctx) -> list
    env = unittest.begin(ctx)
    asserts.equals(env, "version.json", ctx.file.manifest.basename)
    return unittest.end(env)

manifest_target_test = unittest.make(
    _manifest_target_test_impl,
    attrs = {
        "manifest": attr.label(
            allow_single_file = [".json"],
            mandatory = True,
        ),
    },
)
