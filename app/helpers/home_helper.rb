module HomeHelper
  # Paragraphes du texte d'accueil (AboutSection#body) reconnus par leur sujet :
  # ils deviennent des cartes, les autres restent en introduction.
  ABOUT_CARDS = [
    ["Vinyasa", /vinyasa/i],
    ["Yin yoga", /\byin\b/i],
    ["Yoga Famille", /famille/i],
    ["Rando & Yoga", /rando|marche/i]
  ].freeze
  ABOUT_EXTRAS = /cours particuliers|EVJF|événementiel/i

  # Titre saisi tout en majuscules : affiché en minuscules avec majuscule initiale.
  def display_title(title)
    title == title.upcase ? title.downcase.upcase_first : title
  end

  # { intro: [textes], cards: [[titre, texte]], extras: texte ou nil }
  def about_blocks(body)
    blocks = { intro: [], cards: [], extras: nil }

    paragraphs(body).each do |paragraph|
      if blocks[:extras].nil? && paragraph.match?(ABOUT_EXTRAS)
        blocks[:extras] = paragraph
      elsif (card = ABOUT_CARDS.find { |_, pattern| paragraph.match?(pattern) })
        blocks[:cards] << [card.first, paragraph]
      else
        blocks[:intro] << paragraph
      end
    end

    blocks
  end

  # Présentation : les deux premières lignes visibles, la suite repliée,
  # le dernier paragraphe d'une seule ligne (la devise) toujours visible.
  def presentation_parts(content)
    paragraphs = paragraphs(content)
    motto = paragraphs.pop if paragraphs.size > 1 && paragraphs.last.lines.one?
    lines = paragraphs.join("\n\n").lines

    head_size = 0
    visible = 0
    lines.each do |line|
      break if visible == 2

      head_size += 1
      visible += 1 if line.strip.present?
    end

    { head: lines.first(head_size).join.strip, rest: lines.drop(head_size).join.strip, motto: motto }
  end

  # Un créneau par jour de cours régulier, trié du lundi au dimanche.
  def weekly_slots(courses)
    courses.flat_map do |course|
      course.course_schedules
            .select { |cs| cs.weekday.present? && cs.time.present? }
            .map { |cs| { course: course, weekday: cs.weekday, time: cs.time } }
    end.sort_by { |slot| [slot[:weekday], slot[:time]] }
  end

  # "Tous les lundis à 8h"
  def weekly_phrase(weekday, time)
    "Tous les #{ApplicationHelper::WEEKDAYS[weekday].downcase}s à #{short_time(time)}"
  end

  # "Samedi 14 mars à 10h30"
  def date_phrase(start_time)
    "#{l(start_time.to_date, format: '%A %-d %B').capitalize} à #{short_time(start_time)}"
  end

  # 8h00 -> "8h", 10h30 -> "10h30"
  def short_time(time)
    time.strftime("%-Hh%M").delete_suffix("00")
  end

  # "du 14 au 17 mai 2027" / "du 30 mai au 2 juin 2027"
  def stay_dates(hike)
    return l(hike.date, format: "%-d %B %Y") if hike.end_date.blank? || hike.end_date == hike.date

    start_format = hike.date.month == hike.end_date.month && hike.date.year == hike.end_date.year ? "%-d" : "%-d %B"
    "du #{l(hike.date, format: start_format)} au #{l(hike.end_date, format: '%-d %B %Y')}"
  end

  private

  def paragraphs(text)
    text.to_s.gsub("\r\n", "\n").split(/\n\s*\n/).map(&:strip).reject(&:blank?)
  end
end
