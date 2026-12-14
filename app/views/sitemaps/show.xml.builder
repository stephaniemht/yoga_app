host = "https://luniversdessens.com"

xml.instruct! :xml, version: "1.0", encoding: "UTF-8"
xml.urlset xmlns: "http://www.sitemaps.org/schemas/sitemap/0.9" do
  [root_path, courses_path, hikes_path, randonnee_path, *landing_pages.map(&:last)].each do |path|
    xml.url { xml.loc "#{host}#{path}" }
  end

  (@courses + @hikes).each do |record|
    xml.url do
      xml.loc "#{host}#{polymorphic_path(record)}"
      xml.lastmod record.updated_at.iso8601
    end
  end
end
