require 'test_helper'

# Old URLs kept for compatibility: they must keep redirecting.
class LegacyRedirectionsTest < ActionDispatch::IntegrationTest
  REDIRECTIONS = {
    # Old static pages
    '/map.html' => '/en/map',
    '/cheque' => 'https://monero-map.org/cheque/',
    '/crypto_box' => 'https://monero-map.org/crypto_box/',
    '/epicerie' => 'https://libre-market.com/m/epicerie',
    '/c' => 'https://monero-map.org/c/',
    '/c/?foo=bar' => 'https://monero-map.org/c/?foo=bar',

    # English
    '/en/accounting' => '/en/tutorials/accounting',
    '/en/merchants/new' => '/en/merchant_proposals/new',
    '/frequently-asked-questions' => '/en/faq',
    '/en/frequently-asked-questions' => '/en/faq',
    '/glossary' => '/en/glossary',
    '/stats' => '/en/stats',
    '/map/embed' => '/en/map/embed',
    '/map/embed?coins[]=june' => '/en/map/embed?coins[]=june',

    # French
    '/les-marchands/1234-foobar' => '/fr/merchants/1234-foobar',
    '/commercants/new' => '/fr/merchant_proposals/new',
    '/commercants/1234-foobar' => '/fr/merchants/1234-foobar',
    '/les-groupes-locaux' => '/fr/local_groups',
    '/groupes-locaux' => '/fr/local_groups',
    '/les-projets' => '/fr/projects',
    '/les-projets/1234-foobar' => '/fr/projects/1234-foobar',
    '/projets/1234-foobar' => '/fr/projects/1234-foobar',
    '/compta' => '/fr/tutorials/accounting',
    '/comptabilite' => '/fr/tutorials/accounting',
    '/tutoriels/accounting' => '/fr/tutorials/accounting',
    '/le-collectif' => '/fr/collective',
    '/glossaire' => '/fr/glossary',
    '/annuaire' => '/fr/directory',
    '/risques' => '/fr/risks',
    '/foire-aux-questions' => '/fr/faq',
    '/tutoriels' => '/fr/tutorials',
    '/tutoriels/1234-foobar' => '/fr/tutorials/1234-foobar',

    # Spanish
    '/es/los-comerciantes/1234-foobar' => '/es/merchants/1234-foobar',
    '/es/comerciantes/new' => '/es/merchant_proposals/new',
    '/es/comerciantes/1234-foobar' => '/es/merchants/1234-foobar',
    '/es/los-grupos-locales' => '/es/local_groups',
    '/es/grupos-locales' => '/es/local_groups',
    '/es/los-proyectos' => '/es/projects',
    '/es/los-proyectos/1234-foobar' => '/es/projects/1234-foobar',
    '/es/proyectos/1234-foobar' => '/es/projects/1234-foobar',
    '/es/contabilidad' => '/es/tutorials/accounting',
    '/es/tutoriales/accounting' => '/es/tutorials/accounting',
    '/es/el-colectivo' => '/es/collective',
    '/es/glosario' => '/es/glossary',
    '/es/anuario' => '/es/directory',
    '/es/riesgos' => '/es/risks',
    '/es/preguntas-mas-frecuentes' => '/es/faq',

    # Old pages of any locale
    '/fr/projects/accounting' => '/fr/tutorials/accounting',
    '/fr/blogs/flyer' => '/fr/projects/flyer',
    '/fr/projects/local_groups' => '/fr/local_groups',
    '/fr/projects/sticker' => '/fr/projects/cryptobox',
    '/en/projects/sticker' => '/en/projects/cryptobox',

    # Plural URLs of the pages renamed to the singular
    '/directories' => '/directory',
    '/directories/1234-foobar' => '/directory/1234-foobar',
    '/fr/directories' => '/fr/directory',
    '/fr/directories?category=food&page=2' => '/fr/directory?category=food&page=2',
    '/fr/directories/new' => '/fr/directory/new',
    '/fr/directories/1234-foobar' => '/fr/directory/1234-foobar',
    '/fr/directories/1234-foobar/comments/new' => '/fr/directory/1234-foobar/comments/new',
    '/glossaries' => '/glossary',
    '/fr/glossaries' => '/fr/glossary',
    '/fr/glossaries/terms/KYC' => '/fr/glossary/terms/KYC'
  }.freeze

  REDIRECTIONS.each do |path, destination|
    test "should redirect #{path} to #{destination}" do
      get path

      assert_redirected_to destination
    end
  end
end
