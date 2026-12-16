class SubmissionStatusComponent < ViewComponent::Base
  include OntologiesHelper

  # Longer versions are cut; the tooltip shows them in full.
  # e.g. TAX's owl:versionInfo is its 344-character changelog
  MAX_VERSION_LENGTH = 40

  def initialize(submission, latest)
    @submission = submission
    @latest = latest
  end

  # First line only: some versions hold a changelog
  def submission_version
    return unless @submission.version.present?

    full_version.lines.first.strip.truncate(MAX_VERSION_LENGTH)
  end

  # The full version, when cut. tippy renders it as HTML: escape each line, keep the breaks
  def version_tooltip
    return if submission_version == full_version

    full_version.split(/\R/).map { |line| ERB::Util.html_escape(line) }.join('<br>')
  end

  def submission_link
    if @submission.version.present?
      if @submission.ontology.summaryOnly || !@latest
        submission_version
      else
        link_to submission_version, ontology_path(@submission.ontology.acronym)
      end
    end
  end

  def submission_status
    return unless @submission.submissionStatus.present?
    statuses = submission_status2string(@submission)
  end

  private

  def full_version
    @submission.version.to_s.strip
  end

end
  