require "test_helper"

class HikesIntroTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @admin = User.create!(email: "admin@example.com", password: "password123", admin: true)
  end

  test "la page Rando Yoga affiche le texte actuel sans crayon pour les visiteurs" do
    get hikes_path

    assert_select ".local-seo-content h2", HikesIntro::DEFAULTS[:title]
    assert_select ".local-seo-content p", 2
    assert_select ".local-seo-content a.acc-admin", 0
  end

  test "l'admin modifie le texte depuis le crayon" do
    sign_in @admin
    get hikes_path
    assert_select ".local-seo-content a.acc-admin[href=?]", edit_hikes_intro_path

    patch hikes_intro_path, params: { hikes_intro: {
      title: "Randonnée et yoga en montagne",
      body: "En pleine nature sauvage.\r\n\r\nDécouvrez les prochaines randonnées."
    } }
    assert_redirected_to hikes_path

    follow_redirect!
    assert_select ".local-seo-content h2", "Randonnée et yoga en montagne"
    assert_select ".local-seo-content p", "En pleine nature sauvage."
  end

  test "un visiteur ne peut pas modifier le texte" do
    patch hikes_intro_path, params: { hikes_intro: { title: "Piraté" } }

    assert_redirected_to new_user_session_path
    assert_equal HikesIntro::DEFAULTS[:title], HikesIntro.current.title
  end
end
