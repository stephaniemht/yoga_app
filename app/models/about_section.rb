class AboutSection < ApplicationRecord
  has_many_attached :photos do |attachable|
    attachable.variant :large, resize_to_limit: [1200, 1200], format: :webp, saver: { quality: 80 }, preprocessed: true
  end
end
