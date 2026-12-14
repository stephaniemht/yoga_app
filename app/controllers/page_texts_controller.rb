class PageTextsController < ApplicationController
  before_action :require_admin

  def edit
    @textes = PageText.home
  end

  def update
    PageText.update_home(params.require(:page_texts).permit(*PageText::HOME_DEFAULTS.keys))
    redirect_to root_path, notice: "Les textes de l’accueil ont bien été mis à jour."
  end

  private

  def require_admin
    redirect_to root_path, alert: "Accès réservé." unless current_user.admin?
  end
end
