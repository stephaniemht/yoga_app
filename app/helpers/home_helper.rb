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

  # Une ligne par cours régulier, avec tous ses créneaux, triée par premier créneau de la semaine.
  def weekly_courses(courses)
    courses.filter_map do |course|
      schedules = course.course_schedules.select { |cs| cs.weekday.present? && cs.time.present? }
      { course: course, schedules: schedules } if schedules.any?
    end.sort_by { |row| row[:schedules].map { |cs| [cs.weekday, cs.time.strftime("%H%M")] }.min }
  end

  # "Tous les lundis et mercredis à 18h", "Du lundi au jeudi à 18h",
  # "Tous les lundis à 8h et les mercredis à 18h30"
  def schedule_phrase(schedules)
    groups = schedules.sort_by { |cs| [cs.weekday, cs.time.strftime("%H%M")] }.group_by { |cs| short_time(cs.time) }
    parts = groups.each_with_index.map do |(time, items), index|
      days = items.map(&:weekday).uniq
      if days.size >= 3 && days == (days.first..days.last).to_a
        "du #{day_name(days.first)} au #{day_name(days.last)} à #{time}"
      else
        "#{index.zero? ? 'tous les' : 'les'} #{french_sentence(days.map { |day| "#{day_name(day)}s" })} à #{time}"
      end
    end
    french_sentence(parts).upcase_first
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

  # Cours régulier avec une date précise à venir : "Prochaine séance : lundi 21 décembre à 17h15".
  # Rien une fois la date passée.
  def next_session_phrase(course)
    return unless course.recurring? && course.start_time&.future?

    format = course.start_time.year == Date.current.year ? "%A %-d %B" : "%A %-d %B %Y"
    "Prochaine séance : #{l(course.start_time.to_date, format: format)} à #{short_time(course.start_time)}"
  end

  # "1 journée" / "4 jours"
  def stay_length(hike)
    days = (hike.end_date.to_date - hike.date.to_date).to_i + 1
    days > 1 ? "#{days} jours" : "1 journée"
  end

  private

  def day_name(weekday)
    ApplicationHelper::WEEKDAYS[weekday].downcase
  end

  def french_sentence(words)
    words.to_sentence(words_connector: ", ", two_words_connector: " et ", last_word_connector: " et ")
  end

  def paragraphs(text)
    text.to_s.gsub("\r\n", "\n").split(/\n\s*\n/).map(&:strip).reject(&:blank?)
  end
end
