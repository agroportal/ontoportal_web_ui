// Admin index page only (<body class="admin index">).
jQuery(document).ready(function() {
  if (!jQuery(".admin.index").length) {
    return;
  }

  jQuery('a[data-bs-toggle="tab"]').on('shown.bs.tab', function (e) {
    var href = jQuery(e.target).data('href');
    if (typeof href !== 'undefined' && href === '/admin/licenses') {
      jQuery.ajax({
        method: 'GET',
        url: href,
        success: function(data){},
        error: function(data){}
      });
    }
  });
});


