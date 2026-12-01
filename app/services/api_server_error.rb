# The API client raises a bare Exception, not a StandardError, when the API
# answers 5xx (AgroPortal: paths_to_root on SKOS ontologies). Match that class
# only, so Interrupt and the other Exception subclasses still propagate.
#
#   rescue StandardError, ApiServerError
module ApiServerError
  def self.===(error)
    error.instance_of?(Exception)
  end
end
