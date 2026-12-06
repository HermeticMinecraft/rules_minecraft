DOWNLOAD_ARTIFACTS = {
    "client": "client.jar",
    "client_mappings": "client_mappings.txt",
    "server": "server.jar",
    "server_mappings": "server_mappings.txt",
}

LIBRARY_PLATFORMS = (
    "common",
    "linux",
    "osx",
    "windows",
)

def sanitize_version(version):
    # type: (string) -> string
    chars = []
    for i in range(len(version)):
        ch = version[i]
        if ch.isalnum():
            chars.append(ch)
        else:
            chars.append("_")
    return "".join(chars)

def manifest_repo_name(version):
    # type: (string) -> string
    return "minecraft_{}_manifest".format(sanitize_version(version))

def download_repo_name(version, key):
    # type: (string, string) -> string
    return "minecraft_{}_{}".format(sanitize_version(version), key)

def libraries_repo_name(version, platform):
    # type: (string, string) -> string
    return "minecraft_{}_libraries_{}".format(sanitize_version(version), platform)

def assets_repo_name(version):
    # type: (string) -> string
    return "minecraft_{}_assets".format(sanitize_version(version))
