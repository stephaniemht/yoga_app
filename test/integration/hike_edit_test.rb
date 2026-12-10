require "test_helper"

class HikeEditTest < ActionDispatch::IntegrationTest
  include Devise::Test::IntegrationHelpers

  PNG = Base64.decode64("iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==")

  setup do
    @admin = User.create!(email: "admin@example.com", password: "password123", admin: true)
    @hike = Hike.create!(
      user: @admin, title: "Séjour Ubaye", description: "Rando yoga", location: "Ubaye",
      date: Date.new(2027, 7, 1), end_date: Date.new(2027, 7, 3), price: 300
    )
    @hike.carousel_photos.attach([photo("a.png"), photo("b.png"), photo("c.png")])
    sign_in @admin
  end

  def photo(name)
    { io: StringIO.new(PNG), filename: name, content_type: "image/png" }
  end

  def upload(name)
    Rack::Test::UploadedFile.new(StringIO.new(PNG), "image/png", original_filename: name)
  end

  def filenames
    @hike.reload.carousel_photos.map { |p| p.filename.to_s }.sort
  end

  test "supprimer des photos garde les autres modifications du formulaire" do
    to_remove = @hike.carousel_photos.attachments.select { |a| a.filename.to_s != "b.png" }.map(&:id)

    patch hike_path(@hike), params: { hike: { title: "Séjour Ubaye 2027", end_date: "2027-07-04" },
                                      remove_carousel_photo_ids: to_remove }

    assert_redirected_to hike_path(@hike)
    assert_equal "Séjour Ubaye 2027", @hike.reload.title
    assert_equal Date.new(2027, 7, 4), @hike.end_date
    assert_equal ["b.png"], filenames
  end

  test "les nouvelles photos s'ajoutent à celles déjà présentes" do
    patch hike_path(@hike), params: { hike: { carousel_photos: ["", upload("d.png")] } }

    assert_equal %w[a.png b.png c.png d.png], filenames
  end

  test "le formulaire propose de marquer les photos à supprimer" do
    get edit_hike_path(@hike)

    assert_select "input[type=checkbox][name='remove_carousel_photo_ids[]']", 3
  end
end
