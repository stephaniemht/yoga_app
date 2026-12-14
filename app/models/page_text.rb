# Textes de l'accueil modifiables par l'admin. Sans ligne en base, le texte par défaut s'affiche.
class PageText < ApplicationRecord
  # section => { clé => [libellé du champ, texte par défaut] }
  HOME = {
    "Bandeau du haut" => {
      "hero_surtitre" => ["Petit titre", "Randonnée & yoga pour se reconnecter à l’essentiel"],
      "hero_titre" => ["Grand titre (c’est le titre principal pour Google)",
                       "Cours de yoga et randonnées yoga à Barcelonnette, Pra Loup et dans la vallée de l’Ubaye, avec Jennifer Camp."]
    },
    "Pratiquons ensemble" => {
      "pratiquer_titre" => ["Titre", "Pratiquons ensemble"],
      "pratiquer_intro" => ["Phrase d’introduction",
                            "Deux expériences complémentaires pour prendre soin de vous : sur le tapis et en pleine nature."],
      "yoga_titre" => ["Carte 1 : titre", "Yoga"],
      "yoga_texte" => ["Carte 1 : texte",
                       "Détendez votre esprit, renforcez votre corps et retrouvez de la fluidité dans le mouvement grâce au Vinyasa accessible à tous les niveaux."],
      "yoga_lieu" => ["Carte 1 : ligne en couleur", "Studio et plein air, à Barcelonnette et Pra Loup"],
      "rando_yoga_titre" => ["Carte 2 : titre", "Randonnée Yoga"],
      "rando_yoga_texte" => ["Carte 2 : texte",
                             "Marchez, respirez, pratiquez. Des sorties qui mêlent randonnée, yoga et reconnexion à soi au cœur de la nature de l’Ubaye."],
      "rando_yoga_lieu" => ["Carte 2 : ligne en couleur", "Sorties et séjours en montagne"],
      "rando_guidee_titre" => ["Carte 3 : titre", "Randonnée guidée"],
      "rando_guidee_texte" => ["Carte 3 : texte",
                               "Je vous accompagne autour de Barcelonnette et Pra Loup pour vivre des randonnées guidées, pensées pour respirer, marcher et vous reconnecter à l'essentiel."],
      "rando_guidee_lieu" => ["Carte 3 : ligne en couleur", "Demi-journée, journée ou sur mesure"]
    },
    "Prochains événements" => {
      "evenements_titre" => ["Titre", "Prochains Événements Yoga & Rando Yoga"]
    },
    "Contact" => {
      "contact_titre" => ["Titre", "Contact"],
      "contact_accroche" => ["Phrase d’accroche", "Une question sur les cours de yoga ou les randonnées bien-être ?"]
    }
  }.freeze

  HOME_DEFAULTS = HOME.values.reduce(:merge).transform_values(&:last).freeze

  validates :key, presence: true, uniqueness: true, inclusion: { in: HOME_DEFAULTS.keys }

  # { "hero_titre" => "texte affiché", ... }
  def self.home
    HOME_DEFAULTS.merge(where(key: HOME_DEFAULTS.keys).pluck(:key, :content).to_h.compact_blank)
  end

  # Enregistre les textes envoyés ; un champ vidé reprend son texte par défaut.
  def self.update_home(values)
    transaction do
      values.to_h.slice(*HOME_DEFAULTS.keys).each do |key, content|
        content = content.to_s.strip
        if content.blank? || content == HOME_DEFAULTS[key]
          where(key: key).delete_all
        else
          find_or_initialize_by(key: key).update!(content: content)
        end
      end
    end
  end
end
