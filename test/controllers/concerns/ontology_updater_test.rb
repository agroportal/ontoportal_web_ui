require 'test_helper'

class OntologyUpdaterTest < ActiveSupport::TestCase
  class Updater
    include OntologyUpdater
  end

  test 'a new submission does not copy the master file name of the previous one' do
    updater = Updater.new

    refute updater.send(:copyable_submission_params?, :masterFileName, 'pizza.owl')
    assert updater.send(:copyable_submission_params?, :description, 'some description')
  end
end
