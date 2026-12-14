module ApplicationHelper
  WEEKDAYS = [nil, "Lundi", "Mardi", "Mercredi", "Jeudi", "Vendredi", "Samedi", "Dimanche"].freeze

  # Photo envoyée depuis l'admin : version WebP redimensionnée (variante nommée
  # déclarée sur le modèle), ou l'original si le format ne se transforme pas.
  def attachment_image_tag(attachment, variant, **options)
    source = attachment.variable? ? attachment.variant(variant) : attachment
    image_tag source, **options
  end

  # Pages thématiques (référencement), listées dans le pied de page.
  def landing_pages
    [
      ["Séjours yoga & randonnée", sejours_yoga_randonnee_path],
      ["Les pratiques de yoga", pratiques_yoga_path],
      ["Yoga à Pra Loup", yoga_pra_loup_path],
      ["Cours particuliers", cours_particuliers_path],
      ["EVJF & entreprises", evjf_entreprises_path]
    ]
  end

  # "Lundi à 17h15 • Mercredi à 18h30"
  def course_slots(course)
    course.course_schedules
          .select { |cs| cs.weekday.present? && cs.time.present? }
          .sort_by { |cs| [cs.weekday, cs.time] }
          .map { |cs| "#{WEEKDAYS[cs.weekday]} à #{cs.time.strftime('%Hh%M')}" }
          .join(" • ")
  end
end
