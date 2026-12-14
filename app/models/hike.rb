class Hike < ApplicationRecord
  belongs_to :user
  has_one_attached :photo do |attachable|
    attachable.variant :thumb, resize_to_fill: [240, 240], format: :webp, saver: { quality: 80 }, preprocessed: true
    attachable.variant :card, resize_to_limit: [900, 900], format: :webp, saver: { quality: 80 }, preprocessed: true
  end
  has_many_attached :carousel_photos do |attachable|
    attachable.variant :large, resize_to_limit: [1800, 1800], format: :webp, saver: { quality: 80 }, preprocessed: true
  end

  validates :title, :description, :date, :end_date, :location, :price, presence: true

  # URL lisible : /hikes/134-sejour-rando-yoga-... (find("134-...") retrouve l'id 134)
  def to_param
    return unless persisted?

    [id, title.to_s.parameterize.presence].compact.join("-")
  end
end
