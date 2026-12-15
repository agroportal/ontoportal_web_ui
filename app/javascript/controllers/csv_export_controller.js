import { Controller } from "@hotwired/stimulus"

const CSV_DATA_URI = "data:application/csv;charset=utf-8,"

// Makes the clicked link download the table as CSV, one quoted field per
// cell, e.g. "BioPortal User"\r\n"jdoe". Runs before the browser follows it
export default class extends Controller {
  static targets = ["table"]
  static values = { filename: String }

  download(event) {
    const link = event.currentTarget
    link.href = CSV_DATA_URI + encodeURIComponent(this.#csv())
    link.download = this.filenameValue
  }

  #csv() {
    return Array.from(this.tableTarget.rows, (row) => {
      return Array.from(row.cells, (cell) => `"${cell.textContent.trim().replaceAll('"', '""')}"`).join(",")
    }).join("\r\n")
  }
}
