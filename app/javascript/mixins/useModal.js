import { Modal } from "bootstrap";

export class UseModal {

    showModal(element) {
        Modal.getOrCreateInstance(element).show()
    }

    hideModal(element) {
        Modal.getOrCreateInstance(element).hide()
    }

    onClose(element, callback) {
        return element.addEventListener('hidden.bs.modal', callback)
    }
    onCloseRemoveEvent(element, callback){
        return element.removeEventListener('hidden.bs.modal', callback)
    }
}

