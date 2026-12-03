require 'rails_helper'

def project_ids
  Project.all.map(&:identifier)
end

RSpec.describe 'Projects' do
  let(:invalid_project_id) { 'fake' }

  describe 'GET /projects/:id' do
    project_ids.each do |project_id|
      context "when #{project_id} project" do
        subject! { get "/projects/#{project_id}" }

        it { expect(response).to redirect_to project_en_path(project_id) }
      end
    end

    context 'when project does not exist' do
      subject! { get "/projects/#{invalid_project_id}" }

      it { expect(response).to have_http_status :redirect }
    end
  end

  describe 'GET /en/projects/:id content' do
    it_behaves_like 'an article page', Project
  end

  TEST_LOCALES.each do |locale|
    describe "GET /#{locale}/projects/:id" do
      project_ids.each do |project_id|
        context "when #{project_id} project" do
          subject! { get "/#{locale}/projects/#{project_id}" }

          it { expect(response).to have_http_status :ok }
        end
      end

      context 'when project does not exist' do
        subject! { get "/#{locale}/projects/#{invalid_project_id}" }

        it { expect(response).to have_http_status :not_found }
      end
    end
  end
end
