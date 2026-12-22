# Pin npm packages by running ./bin/importmap

pin 'application', preload: :application
pin 'map_embed', preload: :map_embed

pin '@hotwired/turbo-rails', to: 'turbo.min.js'
pin '@hotwired/stimulus', to: 'stimulus.min.js'
pin '@hotwired/stimulus-loading', to: 'stimulus-loading.js'

pin_all_from 'app/javascript/controllers', under: 'controllers', preload: :application

pin '@rails/request.js', to: 'https://ga.jspm.io/npm:@rails/request.js@0.0.13/src/index.js'

pin 'leaflet', to: 'https://cdn.jsdelivr.net/npm/leaflet@2.0.0-beta.6/dist/leaflet.js'
pin 'leaflet.markercluster', to: 'https://cdn.jsdelivr.net/npm/leaflet.markercluster@2.0.0-beta.1/dist/leaflet.markercluster.js'
pin 'leaflet/gesture_handling'
pin 'leaflet/locate_control'
pin 'leaflet/polyline_encoded', preload: :application
pin 'topojson-client', to: 'https://cdn.jsdelivr.net/npm/topojson-client@3.1.0/+esm', preload: :application

pin 'sortablejs', to: 'https://ga.jspm.io/npm:sortablejs@1.15.7/modular/sortable.core.esm.js', preload: :application
pin 'pele', to: 'https://cdn.jsdelivr.net/npm/pele@1.13.0/dist/pele.js', preload: :application
