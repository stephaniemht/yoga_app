class Presentation < ApplicationRecord
  has_one_attached :photo do |attachable|
    attachable.variant :medium, resize_to_limit: [800, 800], format: :webp, saver: { quality: 80 }, preprocessed: true
  end
end
