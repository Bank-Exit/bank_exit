# Redirects the HTML requests of actions rendered only as Turbo Stream:
# a link opened in a new tab or followed by a crawler would otherwise
# raise `ActionController::UnknownFormat`.
module TurboStreamOnly
  extend ActiveSupport::Concern

  class_methods do
    # Must be declared after the callbacks loading the records the
    # fallback redirects to.
    #
    # @param actions [Array<Symbol>]
    # @param fallback [Proc] evaluated in the controller, returns the
    #   redirection target of the HTML requests
    def turbo_stream_only(*actions, fallback: -> { root_path })
      before_action(only: actions) do
        redirect_to instance_exec(&fallback) unless request.format.turbo_stream?
      end
    end
  end
end
