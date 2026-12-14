require "test_helper"

class ListingPagesTest < ActionDispatch::IntegrationTest
  setup do
    @admin = User.create!(email: "admin@example.com", password: "password123", admin: true)
  end

  test "la liste des cours montre une carte par cours avec ses horaires en phrase" do
    course = Course.create!(user: @admin, title: "FIT YOGA", location: "Barcelonnette", recurring: true, price: 15,
                            course_schedules_attributes: [{ weekday: 2, time: "08:00" }, { weekday: 4, time: "08:00" }])
    Course.create!(user: @admin, title: "Cours caché", location: "Pra Loup", suspended: true, price: 15,
                   start_time: 1.month.from_now)

    get courses_path

    assert_select "h1", "Cours de yoga à Barcelonnette"
    assert_select "a.liste-carte", 1
    assert_select "a.liste-carte[href=?]", course_path(course) do
      assert_select ".acc-phrase", "Tous les mardis et jeudis à 8h"
      assert_select ".acc-prix", "15 €"
      assert_select ".acc-bouton", "Plus d'informations"
    end
  end

  test "la liste des randonnées montre une carte par séjour avec ses dates" do
    hike = Hike.create!(user: @admin, title: "Séjour au Vivier", location: "Gîte du Vivier", description: "Rando",
                        date: Date.new(2027, 5, 13), end_date: Date.new(2027, 5, 16), price: 550)

    get hikes_path

    assert_select "h1", "Randonnées yoga en Ubaye"
    assert_select "a.liste-carte[href=?]", hike_path(hike) do
      assert_select ".acc-jour", "Du 13 au 16 mai 2027"
      assert_select ".acc-heure", "4 jours"
      assert_select ".acc-prix", "550 €"
    end
  end
end
