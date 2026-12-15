// Yasgui weighs about 1 MB minified: loaded on the pages that show it, as
// its own esbuild chunk, not with every page's bundle
export const getYasgui = async (elem, config) => {
    const { default: Yasgui } = await import("@triply/yasgui")

    return new Yasgui(elem, config)
}
