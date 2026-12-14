require "test_helper"

class SeoTest < ActionDispatch::IntegrationTest
  PNG = Base64.decode64("iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==")

  setup do
    @admin = User.create!(email: "admin@example.com", password: "password123", admin: true)
    @course = Course.create!(user: @admin, title: "Yoga Vinyasa Pra Loup", location: "Pra Loup", start_time: 1.week.from_now)
    @suspended = Course.create!(user: @admin, title: "Cours suspendu", location: "Jausiers", start_time: 1.week.from_now, suspended: true)
    @hike = Hike.create!(user: @admin, title: "Séjour Rando & Yoga", description: "Rando", location: "Ceillac",
                         date: 1.month.from_now.to_date, end_date: 1.month.from_now.to_date + 3, price: 550)
  end

  test "le sitemap liste les pages, les cours visibles et les séjours avec leur adresse lisible" do
    get "/sitemap.xml"

    assert_response :success
    assert_equal "application/xml", response.media_type
    locs = Nokogiri::XML(response.body).remove_namespaces!.xpath("//loc").map(&:text)
    assert_includes locs, "https://luniversdessens.com/"
    assert_includes locs, "https://luniversdessens.com/courses"
    assert_includes locs, "https://luniversdessens.com/courses/#{@course.id}-yoga-vinyasa-pra-loup"
    assert_includes locs, "https://luniversdessens.com/hikes/#{@hike.id}-sejour-rando-yoga"
    assert_not locs.any? { |loc| loc.include?("/courses/#{@suspended.id}") }
  end

  test "les pages thématiques sont publiques, décrites pour Google et dans le sitemap" do
    get "/sitemap.xml"
    locs = Nokogiri::XML(response.body).remove_namespaces!.xpath("//loc").map(&:text)

    %w[/sejours-yoga-randonnee /evjf-entreprises-yoga-randonnee /cours-particuliers-yoga /yoga-pra-loup /pratiques-de-yoga].each do |path|
      get path

      assert_response :success, path
      assert_select "h1", 1
      assert_select "script[type='application/ld+json']", /"@type":"Service"/
      assert_select "footer a[href=?]", path
      assert_includes locs, "https://luniversdessens.com#{path}"
    end
  end

  test "les pages thématiques listent les cours et séjours à venir" do
    get "/yoga-pra-loup"
    assert_select ".landing-events a[href=?]", "/courses/#{@course.id}-yoga-vinyasa-pra-loup"
    assert_select ".landing-events a", text: "Cours suspendu", count: 0

    get "/sejours-yoga-randonnee"
    assert_select ".landing-events a[href=?]", "/hikes/#{@hike.id}-sejour-rando-yoga"
  end

  test "l'ancienne adresse du sitemap renvoie vers la nouvelle" do
    get "/sitemap.xml.gz"

    assert_redirected_to "/sitemap.xml"
    assert_equal 301, response.status
  end

  test "les anciennes adresses des cours et séjours redirigent en 301 vers l'adresse lisible" do
    get "/courses/#{@course.id}"
    assert_redirected_to "/courses/#{@course.id}-yoga-vinyasa-pra-loup"
    assert_equal 301, response.status

    get "/hikes/#{@hike.id}"
    assert_redirected_to "/hikes/#{@hike.id}-sejour-rando-yoga"
    assert_equal 301, response.status

    get "/courses/#{@course.id}-yoga-vinyasa-pra-loup"
    assert_response :success
    assert_select "link[rel=canonical][href=?]", "https://luniversdessens.com/courses/#{@course.id}-yoga-vinyasa-pra-loup"
  end

  test "les photos envoyées sont servies en version redimensionnée" do
    @course.photo.attach(io: StringIO.new(PNG), filename: "grande.png", content_type: "image/png")

    get courses_path

    assert_response :success
    assert_select "img.course-photo[src*='/rails/active_storage/representations/'][alt=?]", "Yoga Vinyasa Pra Loup"
  end
end
