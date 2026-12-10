require "test_helper"

class CourseEditTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  setup do
    @admin = User.create!(email: "admin@example.com", password: "password123", admin: true)
    @course = Course.create!(
      user: @admin, title: "Yoga Vinyasa", location: "Barcelonnette", recurring: true,
      course_schedules_attributes: [
        { weekday: 3, time: "18:30" }, { weekday: 3, time: "18:30" }, { weekday: 6, time: "18:00" }
      ]
    )
    sign_in @admin
  end

  test "chaque créneau du formulaire porte un champ de suppression piloté par le nombre de jours" do
    get edit_course_path(@course)

    assert_response :success
    assert_select "input[type=hidden][name$='[_destroy]'][data-course-recurring-target=destroy]", 7
  end

  test "les créneaux masqués sont supprimés à l'enregistrement" do
    first, second, third = @course.course_schedules.order(:id).to_a

    patch course_path(@course), params: { course: {
      title: "Yoga Vinyasa",
      course_schedules_attributes: {
        "0" => { id: first.id, weekday: 3, time: "18:30", _destroy: "0" },
        "1" => { id: second.id, weekday: 3, time: "18:30", _destroy: "1" },
        "2" => { id: third.id, weekday: 6, time: "18:00", _destroy: "1" }
      }
    } }

    assert_redirected_to course_path(@course)
    assert_equal [first.id], @course.reload.course_schedules.pluck(:id)
  end
end
