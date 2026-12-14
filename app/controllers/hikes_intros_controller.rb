class HikesIntrosController < ApplicationController
  before_action :require_admin
  before_action :set_hikes_intro

  def edit
  end

  def update
    if @hikes_intro.update(hikes_intro_params)
      redirect_to hikes_path, notice: "Le texte de présentation a bien été mis à jour."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  private

  def set_hikes_intro
    @hikes_intro = HikesIntro.current
  end

  def hikes_intro_params
    params.require(:hikes_intro).permit(:title, :body)
  end

  def require_admin
    redirect_to root_path, alert: "Accès réservé." unless current_user.admin?
  end
end
