require "test_helper"

class HomeTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @admin = User.create!(email: "admin@example.com", password: "password123", admin: true)
    @course = Course.create!(
      user: @admin, title: "FIT YOGA", location: "Studio Mouv'&Fit à Barcelonnette", recurring: true,
      duration: "1H", price: 15, course_schedules_attributes: [{ weekday: 2, time: "08:00" }]
    )
    @hikes = 4.times.map do |i|
      Hike.create!(user: @admin, title: "Séjour #{i}", description: "Rando", location: "Ceillac",
                   date: Date.current + 30 + i, end_date: Date.current + 33 + i, price: 550)
    end
    AboutSection.create!(
      title: "RANDONNÉE & YOGA POUR SE RECONNECTER À L’ESSENTIEL",
      body: "Je vous invite à venir vous déposer.\r\n\r\nLe Vinyasa est une pratique dynamique.\r\n\r\n" \
            "Le Yin yoga, vous permettra de relâcher vos tensions.\r\n\r\n" \
            "Je propose également des cours particuliers et je vous accompagne dans vos projets événementiels ( EVJF, ...)"
    )
    Presentation.create!(content: "Je suis Jennifer.\r\nJe suis monitrice de ski.\r\nLa Nature est ma passion.\r\n\r\nMon Mantra : Respire")
  end

  test "l'accueil présente le planning, les trois prochains séjours et le texte rangé par pratique" do
    get root_path

    assert_response :success
    assert_select ".acc-planning a[href=?]", course_path(@course) do
      assert_select ".acc-phrase", "Tous les mardis à 8h"
      assert_select ".acc-semaine .actif", 1
      assert_select ".acc-heure", "Durée du cours : 1h"
      assert_select ".acc-bouton", "Plus d'informations"
    end
    assert_select ".acc-planning li", 1
    assert_select ".acc-sejour", 3
    assert_select ".acc-sejour-vedette[href=?]", hike_path(@hikes.first)
    assert_select "a[href=?]", courses_path, text: "Voir tous les cours de yoga"
    assert_select "a[href=?]", hikes_path, text: "Voir toutes les randonnées"
    assert_select ".acc-tete h2", "Randonnée & yoga pour se reconnecter à l’essentiel"
    assert_equal ["Vinyasa", "Yin yoga"], css_select(".acc-pratique h3").map(&:text)
    assert_select ".acc-encart a[href=?]", cours_particuliers_path
    assert_select ".acc-jennifer details", /La Nature est ma passion/
    assert_select ".acc-devise", "Mon Mantra : Respire"
    assert_select "#evenements"
    assert_select ".acc-admin", 0
  end

  test "un cours plusieurs fois par semaine n'occupe qu'une ligne du planning" do
    @course.course_schedules.create!(weekday: 4, time: "08:00")
    get root_path

    assert_select ".acc-planning li", 1
    assert_select ".acc-phrase", "Tous les mardis et jeudis à 8h"
    assert_select ".acc-semaine .actif", 2
  end

  test "l'admin retrouve ses boutons de modification sur l'accueil" do
    sign_in @admin
    get root_path

    assert_select "a.acc-admin[href=?]", edit_about_section_path(AboutSection.first)
    assert_select "a.acc-admin[href=?]", edit_presentation_path(Presentation.first)
  end
end
