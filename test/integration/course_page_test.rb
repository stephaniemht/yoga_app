require "test_helper"

class CoursePageTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @admin = User.create!(email: "admin@example.com", password: "password123", admin: true)
    @course = Course.create!(
      user: @admin, title: "FIT YOGA", location: "Studio Mouv'&Fit à Barcelonnette", recurring: true,
      description: "Un cours tonique.", duration: "1H", price: 15,
      course_schedules_attributes: [{ weekday: 2, time: "08:00" }]
    )
  end

  test "la fiche du cours résume horaires, lieu, durée et tarif et propose de réserver" do
    get course_path(@course)

    assert_select "h1.fiche-titre", "FIT YOGA"
    assert_select ".fiche-infos dd", "Tous les mardis à 8h"
    assert_select ".fiche-infos dd", "Studio Mouv'&Fit à Barcelonnette"
    assert_select ".fiche-infos dd", "1h"
    assert_select ".fiche-infos dd", "15 €"
    assert_select ".fiche-description", /Un cours tonique/
    assert_select "a[href='tel:+33695218666']", "Appeler pour réserver"
    assert_select "a.fiche-retour[href=?]", courses_path
    assert_select ".admin-actions", 0
  end

  test "un cours régulier affiche sa prochaine séance tant qu'elle est à venir" do
    @course.update!(start_time: Time.zone.local(2030, 1, 7, 17, 15))
    get course_path(@course)
    assert_select ".fiche-infos dd", "Tous les mardis à 8h"
    assert_select ".fiche-infos dd.fiche-note", "Prochaine séance : lundi 7 janvier 2030 à 17h15"

    @course.update!(start_time: 2.days.ago)
    get course_path(@course)
    assert_select ".fiche-infos dd.fiche-note", 0
    assert_select ".fiche-infos > div:first-child dd", 1
  end

  test "l'admin garde ses boutons Modifier et Supprimer" do
    sign_in @admin
    get course_path(@course)

    assert_select ".admin-actions a[href=?]", edit_course_path(@course), "Modifier"
  end
end
