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
