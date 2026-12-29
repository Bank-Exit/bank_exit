require 'test_helper'

class JourneyPresenterTest < ActiveSupport::TestCase
  test 'should resolve the articles of every link' do
    links = collect_links(JourneyPresenter.new.audiences) +
            collect_links(JourneyPresenter.new.resource_groups)

    assert_operator links.size, :>, 30

    links.each do |link|
      assert link[:record].present? || link[:route].present?
    end
  end

  test 'should key the anchors by a locale having its own template' do
    collect_anchored_links.each do |link|
      record = link[:record]
      views = "app/views/#{record.model_name.plural}/#{record.identifier.underscore}"

      link[:anchors].each_key do |locale|
        templates = Rails.root.glob("#{views}/show.{#{locale}.html,html}.*")

        assert_predicate templates, :any?,
                         "#{record.identifier} has no #{locale} template"
      end
    end
  end

  test 'should anchor every targeted section in French' do
    collect_anchored_links.each do |link|
      assert link[:anchors].key?(:fr),
             "#{link[:record].identifier} has no French anchor"
    end
  end

  test 'should translate every label in every locale' do
    presenter = JourneyPresenter.new
    audiences = presenter.audiences

    labels = {
      'journeys.show.audiences' => audiences.pluck(:key),
      'journeys.show.objectives' => audiences.flat_map do |audience|
        audience[:objectives].pluck(:key)
      end,
      'journeys.show.steps' => step_keys(audiences),
      'journeys.show.hints' => collect_links(audiences).filter_map { |link| link[:hint] }.uniq,
      'journeys.show.badges' => %i[prerequisite optional choice or],
      'journeys.show.common' => [:title, *presenter.resource_groups.pluck(:key)]
    }

    I18n.available_locales.each do |locale|
      labels.each do |scope, keys|
        keys.each do |key|
          assert I18n.exists?("#{scope}.#{key}", locale), "#{scope}.#{key} missing in #{locale}"
        end
      end

      assert I18n.exists?('journeys.show.title', locale)
      assert I18n.exists?('journeys.show.headline', locale)
    end
  end

  private

  # The links targeting a section of an article.
  def collect_anchored_links
    collect_links(JourneyPresenter.new.audiences).select { |link| link[:anchors] }
  end

  # Walks the structure and returns the hashes of its links.
  def collect_links(node, links = [])
    case node
    when Array
      node.each { |child| collect_links(child, links) }
    when Hash
      if node[:record] || node[:route]
        links << node
      else
        node.each_value { |value| collect_links(value, links) }
      end
    end

    links
  end

  def step_keys(audiences)
    objectives(audiences).flat_map do |objective|
      objective[:steps].map { |step| step[:key] }
    end
  end

  def objectives(audiences)
    audiences.flat_map { |audience| audience[:objectives] }
  end
end
