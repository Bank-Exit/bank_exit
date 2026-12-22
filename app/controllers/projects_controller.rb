class ProjectsController < PublicController
  include Articlable

  before_action :set_project, only: :show

  # @route GET /fr/projects {locale: "fr"} (projects_fr)
  # @route GET /es/projects {locale: "es"} (projects_es)
  # @route GET /de/projects {locale: "de"} (projects_de)
  # @route GET /it/projects {locale: "it"} (projects_it)
  # @route GET /en/projects {locale: "en"} (projects_en)
  # @route GET /projects
  def index
    @projects = Project.all(decorate: true)

    # Collage of the project banners, also shown in the header.
    set_meta_tags helpers.share_image_tags(helpers.image_url('projects/collage.jpg'))
  end

  # @route GET /fr/projects/:id {locale: "fr"} (project_fr)
  # @route GET /es/projects/:id {locale: "es"} (project_es)
  # @route GET /de/projects/:id {locale: "de"} (project_de)
  # @route GET /it/projects/:id {locale: "it"} (project_it)
  # @route GET /en/projects/:id {locale: "en"} (project_en)
  # @route GET /projects/:id
  def show
    prepare_article_page(@project)
  end

  private

  def set_project
    @project = Project.find(identifier, decorate: true)
  end

  def identifier
    params[:id].presence || 'cryptobox'
  end
end
