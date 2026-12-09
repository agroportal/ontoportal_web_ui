jQuery(document).ready(function() {

  jQuery('#changeRequestModal').on('submit', function() {
    bootstrap.Modal.getOrCreateInstance(this).hide();
  });

});
