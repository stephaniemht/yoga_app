namespace :images do
  desc "Génère les versions WebP (variantes nommées) des photos déjà envoyées"
  task preprocess: :environment do
    { Course => %i[photo], Hike => %i[photo carousel_photos], AboutSection => %i[photos], Presentation => %i[photo] }.each do |model, names|
      names.each do |name|
        variants = model.reflect_on_attachment(name).named_variants.keys

        ActiveStorage::Attachment.where(record_type: model.name, name: name.to_s).includes(:blob).find_each do |attachment|
          next unless attachment.variable?

          variants.each { |variant| attachment.variant(variant).processed }
          puts "#{model.name}##{attachment.record_id} #{name} : #{variants.join(', ')}"
        rescue StandardError => e
          puts "ÉCHEC #{model.name}##{attachment.record_id} #{name} : #{e.class} #{e.message}"
        end
      end
    end
  end
end
