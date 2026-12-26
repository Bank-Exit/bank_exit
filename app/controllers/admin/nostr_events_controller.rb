module Admin
  class NostrEventsController < BaseController
    add_breadcrumb :i18n_resource_name, :admin_nostr_events_path

    # @route GET /fr/admin/nostr_events {locale: "fr"} (admin_nostr_events_fr)
    # @route GET /es/admin/nostr_events {locale: "es"} (admin_nostr_events_es)
    # @route GET /de/admin/nostr_events {locale: "de"} (admin_nostr_events_de)
    # @route GET /it/admin/nostr_events {locale: "it"} (admin_nostr_events_it)
    # @route GET /en/admin/nostr_events {locale: "en"} (admin_nostr_events_en)
    # @route GET /admin/nostr_events
    def index
      authorize!

      @pagy, @nostr_events = pagy(NostrEvent.order(published_on: :desc, id: :desc))
    end

    # @route GET /fr/admin/nostr_events/:id {locale: "fr"} (admin_nostr_event_fr)
    # @route GET /es/admin/nostr_events/:id {locale: "es"} (admin_nostr_event_es)
    # @route GET /de/admin/nostr_events/:id {locale: "de"} (admin_nostr_event_de)
    # @route GET /it/admin/nostr_events/:id {locale: "it"} (admin_nostr_event_it)
    # @route GET /en/admin/nostr_events/:id {locale: "en"} (admin_nostr_event_en)
    # @route GET /admin/nostr_events/:id
    def show
      authorize!

      @nostr_event = NostrEvent.find(params.expect(:id))
    end
  end
end
