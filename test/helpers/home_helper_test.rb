require "test_helper"

class HomeHelperTest < ActionView::TestCase
  Slot = Struct.new(:weekday, :time)

  def slots(*pairs)
    pairs.map { |weekday, time| Slot.new(weekday, Time.zone.parse(time)) }
  end

  test "un seul jour" do
    assert_equal "Tous les lundis à 8h", schedule_phrase(slots([1, "08:00"]))
  end

  test "plusieurs jours à la même heure" do
    assert_equal "Tous les mercredis et jeudis à 18h30", schedule_phrase(slots([4, "18:30"], [3, "18:30"]))
    assert_equal "Tous les lundis, mercredis et vendredis à 9h", schedule_phrase(slots([1, "09:00"], [3, "09:00"], [5, "09:00"]))
  end

  test "jours qui se suivent" do
    assert_equal "Du lundi au jeudi à 18h", schedule_phrase(slots([1, "18:00"], [2, "18:00"], [3, "18:00"], [4, "18:00"]))
  end

  test "heures différentes selon les jours" do
    assert_equal "Tous les lundis à 8h et les mercredis à 18h30", schedule_phrase(slots([3, "18:30"], [1, "08:00"]))
  end
end
