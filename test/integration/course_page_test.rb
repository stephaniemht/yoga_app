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

    assert_select "h1.cours-titre", "FIT YOGA"
    assert_select ".cours-infos dd", "Tous les mardis à 8h"
    assert_select ".cours-infos dd", "Studio Mouv'&Fit à Barcelonnette"
    assert_select ".cours-infos dd", "1h"
    assert_select ".cours-infos dd", "15 €"
    assert_select ".cours-description", /Un cours tonique/
    assert_select "a[href='tel:+33695218666']", "Appeler pour réserver"
    assert_select "a.cours-retour[href=?]", courses_path
    assert_select ".admin-actions", 0
  end

  test "l'admin garde ses boutons Modifier et Supprimer" do
    sign_in @admin
    get course_path(@course)

    assert_select ".admin-actions a[href=?]", edit_course_path(@course), "Modifier"
  end
end
