require 'test_helper'
require 'tempfile'

class YamlLoadableTest < ActiveSupport::TestCase
  test 'should permit dates with and without code reloading' do
    loader = Class.new { include YamlLoadable }

    Tempfile.create(['dates', '.yml']) do |file|
      file.write("published_on: 2026-01-02\n")
      file.flush

      assert_equal Date.new(2026, 1, 2), loader.load_yaml(file.path)['published_on']

      stub_method(Rails.application.config, :enable_reloading, ->(*) { true }) do
        assert_equal Date.new(2026, 1, 2), loader.load_yaml(file.path)['published_on']
      end
    end
  end
end
