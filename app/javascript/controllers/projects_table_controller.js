import { Controller } from "@hotwired/stimulus"
import DataTable from "datatables.net-dt"

// Connects to data-controller="projects-table" on the static wrapper around #projects.
// data-controller sits on the wrapper (not the <table>) because DataTables wraps the
// table in its own <div>, which would otherwise re-trigger Stimulus connect/disconnect.
export default class extends Controller {
  static targets = ["table"]

  tableTargetConnected(table) {
    new DataTable(table, {
      autoWidth: false,
      lengthChange: false,
      searching: false,
      info: false,
      paging: false,
      stripeClasses: ["", "alt"]
    })
    // Restore full width after DataTables adjusts the table layout.
    table.style.width = "100%"
  }
}
