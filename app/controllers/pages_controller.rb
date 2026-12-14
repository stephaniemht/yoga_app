class PagesController < ApplicationController
  skip_before_action :authenticate_user!, only: [ :home, :randonnee, :sejours, :evjf, :cours_particuliers, :pra_loup, :pratiques, :privacy_policy, :legal_mentions ]

  def home
    # 🌿 Cours de yoga ponctuels (non récurrents) à venir : on en prend 2
    @upcoming_courses = Course
      .where(recurring: [false, nil], suspended: [false, nil])
      .where("start_time >= ?", Time.current)
      .order(:start_time)
      .limit(2)

    # 🔁 Cours de yoga réguliers (toujours visibles tant qu'ils ne sont pas suspendus)
    @recurring_courses = Course
      .where(recurring: true, suspended: [false, nil])
      .includes(:course_schedules)

    # 🥾 Prochains séjours / randonnées (le premier est mis en avant)
    @upcoming_hikes = Hike
      .where("date >= ?", Date.current)
      .order(:date, :time)
      .limit(3)

    @textes = PageText.home
    @presentation = Presentation.first_or_create
    @about_section = AboutSection.first_or_create!(
      title: "RANDONNÉE & YOGA POUR SE RECONNECTER À L’ESSENTIEL"
    )
  end

  def randonnee
  end

  def sejours
    @hikes = Hike.where("date >= ?", Date.current).order(:date, :time)
  end

  def evjf
  end

  def cours_particuliers
  end

  def pra_loup
    @courses = visible_courses.where("location ILIKE ?", "%pra loup%")
  end

  def pratiques
    @courses = visible_courses
  end

  private

  def visible_courses
    Course.where(suspended: [false, nil]).includes(:course_schedules).order(:title)
  end
end
