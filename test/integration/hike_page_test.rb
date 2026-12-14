require "test_helper"

class HikePageTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @admin = User.create!(email: "admin@example.com", password: "password123", admin: true)
    @hike = Hike.create!(user: @admin, title: "Séjour au Vivier", location: "Gîte du Vivier",
                         description: "Ligne un\r\nLigne deux", date: Date.new(2027, 5, 13),
                         end_date: Date.new(2027, 5, 16), time: "09:00", price: 550)
  end

  test "la fiche du séjour résume dates, lieu, durée et tarif et propose de réserver" do
    get hike_path(@hike)

    assert_select "h1.fiche-titre", "Séjour au Vivier"
    assert_select ".fiche-infos dd", "Du 13 au 16 mai 2027"
    assert_select ".fiche-infos dd", "Départ à 9h"
    assert_select ".fiche-infos dd", "Gîte du Vivier"
    assert_select ".fiche-infos dd", "4 jours"
    assert_select ".fiche-infos dd", "550 €"
    assert_select ".fiche-description", "Ligne un\nLigne deux"
    assert_select ".fiche-description br", 0
    assert_select "a[href='tel:+33695218666']", "Appeler pour réserver"
    assert_select "a.fiche-retour[href=?]", hikes_path
    assert_select ".admin-actions", 0
  end

  test "l'admin garde ses boutons Modifier et Supprimer" do
    sign_in @admin
    get hike_path(@hike)

    assert_select ".admin-actions a[href=?]", edit_hike_path(@hike), "Modifier"
  end
end
