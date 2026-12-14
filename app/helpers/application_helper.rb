module ApplicationHelper
  # Photo envoyée depuis l'admin : version WebP redimensionnée (variante nommée
  # déclarée sur le modèle), ou l'original si le format ne se transforme pas.
  def attachment_image_tag(attachment, variant, **options)
    source = attachment.variable? ? attachment.variant(variant) : attachment
    image_tag source, **options
  end
end
