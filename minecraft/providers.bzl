MinecraftVersionInfo = provider(
    doc = "Metadata for a registered Minecraft game version.",
    fields = {
        "id": "Minecraft version ID (e.g. '1.21.1').",
        "manifest": "File: the version.json manifest file.",
        "main_class": "Client main class name (e.g. 'net.minecraft.client.main.Main').",
        "asset_index": "Asset index ID string (e.g. '17').",
        "min_java_version": "Minimum required Java major version int (e.g. 21).",
    },
)
