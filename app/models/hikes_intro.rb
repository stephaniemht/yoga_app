# Texte de présentation de la page « Rando Yoga » (/hikes), modifiable par l'admin.
class HikesIntro < ApplicationRecord
  DEFAULTS = {
    title: "Randonnée à Barcelonnette et séjours rando yoga en Ubaye",
    body: "Partez avec Jennifer Camp, accompagnatrice en montagne et professeure de yoga, " \
          "pour une randonnée autour de Barcelonnette, Pra Loup et dans la vallée de l’Ubaye. " \
          "Les sorties associent marche, nature, respiration et pratique du yoga.\n\n" \
          "Découvrez les prochaines randonnées yoga, journées en montagne, treks et séjours " \
          "bien-être, avec les dates, lieux et tarifs de chaque expérience."
  }.freeze

  def self.current
    first || create!(DEFAULTS)
  end
end
