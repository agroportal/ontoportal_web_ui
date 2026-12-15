import { Controller } from '@hotwired/stimulus'

const TREE_VIEW_PAGES = ['classes', 'properties', 'schemes', 'collections', 'instances']

// Connects to data-controller="simple-tree"
export default class extends Controller {

  static values = {
    autoClick: { type: Boolean, default: false }
  }

  connect () {
    this.#centerTreeView()
  }

  disconnect () {
    clearTimeout(this.centerTreeTimeout);
    if (this.boundTooManyChildrenClick) {
      jQuery(this.element).off('click', '.too_many_children_override', this.boundTooManyChildrenClick);
      this.boundTooManyChildrenClick = null;
    }
  }

  select (event) {
    // Parent paths mode highlights every occurrence of the selected class
    this.element.querySelectorAll('a.active').forEach(link => link.classList.remove('active'))
    event.currentTarget.classList.add('active')
    this.#afterClick(event.currentTarget)
  }

  toggleChildren (event) {
    event.preventDefault()
    event.target.classList.toggle('fa-chevron-right')
    event.target.classList.toggle('fa-chevron-down')
    event.target.nextElementSibling.nextElementSibling.classList.toggle('hidden')
  }

  #centerTreeView() {
    this.centerTreeTimeout = setTimeout(() => {
      const location = window.location.href;

      const isTreeViewPage = TREE_VIEW_PAGES.some(param => location.includes(`p=${param}`));

      if (isTreeViewPage) {
        const activeElem = this.element.querySelector('.tree-link.active');
        
        if (activeElem) {
          activeElem.scrollIntoView({ block: 'center' });
          window.scrollTo({ top: 0 });
          
          if (this.autoClickValue) {
            activeElem.click();
          }
        }
        
        this.#onClickTooManyChildrenInit();
      }
    }, 0);
  }

  #onClickTooManyChildrenInit () {
    this.boundTooManyChildrenClick = (event) => {
      event.preventDefault()
      const link = jQuery(event.currentTarget);
      const url = link.attr('href');
      const result = link.closest('ul');
      result.html('<img src=\'/images/tree/spinner.gif\'>')
      jQuery.ajax({
        url: url,
        context: result,
        success: function (data) {
          this.html(data)
          this.simpleTreeCollection.get(0).setTreeNodes(this)
        },
        error: function () {
          this.html('<div style=\'background: #eeeeee; padding: 5px; width: 80%;\'>Problem getting children. <a href=\'' + url + '\' class=\'too_many_children_override\'>Try again</a></div>')
        }
      })
    }
    jQuery(this.element).on('click', '.too_many_children_override', this.boundTooManyChildrenClick);
  }

  #afterClick (node) {
    this.element.dispatchEvent(new CustomEvent('clicked', {
      detail: {
        node: node,
        data: { ...node.dataset }
      }, bubbles: true
    }))
  }
}
