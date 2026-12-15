// Entry point for the build script in your package.json


import { Turbo } from "@hotwired/turbo-rails";
import DataTable from "datatables.net-bs5";
import "./controllers";
import "./component_controllers";
import * as bootstrap from "bootstrap";

// Expose DataTables for legacy Sprockets scripts (bp_admin.js) that initialize
// tables outside the esbuild bundle.
window.DataTable = DataTable;

// Expose Bootstrap for legacy Sprockets scripts and inline view scripts
// (e.g. bootstrap.Modal.getOrCreateInstance(element).hide()).
window.bootstrap = bootstrap;

Turbo.session.drive = false;
Turbo.config.forms.confirm = (message) => {
    return new Promise((resolve, reject) => {
        alertify.confirm(message, (e) => {
            resolve(e)
        })
    })
}


