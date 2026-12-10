// esbuild aliases `jquery` to this file (package.json "build"), so DataTables
// extends the Sprockets jQuery from vendor.js instead of bundling a second
// copy. vendor.js is a classic script: it has run before this module.
export default window.jQuery;
