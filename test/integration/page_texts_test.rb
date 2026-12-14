require "test_helper"

class PageTextsTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @admin = User.create!(email: "admin@example.com", password: "password123", admin: true)
  end

  test "l'accueil affiche les textes d'origine tant que rien n'est modifié" do
    get root_path

    assert_select "h1", PageText::HOME_DEFAULTS["hero_titre"]
    assert_select ".acc-porte h3", "Randonnée Yoga"
    assert_select "a[href^=?]", edit_page_texts_path, 0
  end

  test "l'admin modifie un texte depuis le crayon, et un champ vidé reprend le texte d'origine" do
    sign_in @admin
    get root_path
    assert_select "a.acc-admin[href^=?]", edit_page_texts_path, 4

    get edit_page_texts_path
    assert_response :success
    assert_select "textarea[name='page_texts[rando_yoga_texte]']", /nature de l’Ubaye/

    patch page_texts_path, params: { page_texts: {
      rando_yoga_texte: "Marchez, respirez, pratiquez en montagne, dans un environnement naturel et sauvage.",
      hero_titre: ""
    } }
    assert_redirected_to root_path

    follow_redirect!
    assert_select ".acc-porte p", "Marchez, respirez, pratiquez en montagne, dans un environnement naturel et sauvage."
    assert_select "h1", PageText::HOME_DEFAULTS["hero_titre"]
    assert_equal 1, PageText.count
  end

  test "un visiteur ne peut pas modifier les textes" do
    patch page_texts_path, params: { page_texts: { hero_titre: "Piraté" } }

    assert_redirected_to new_user_session_path
    assert_equal 0, PageText.count
  end
end
