class HikesController < ApplicationController
  skip_before_action :authenticate_user!, only: [:index, :show]

  def index
    @hikes = Hike.order(date: :asc)
    @hikes_intro = HikesIntro.current
  end

  def show
    @hike = Hike.find(params[:id])
    redirect_to hike_path(@hike), status: :moved_permanently if params[:id] != @hike.to_param
  end

  def new
    @hike = Hike.new
  end

  def create
    @hike = Hike.new(hike_params)
    @hike.user = current_user

    if @hike.save
      redirect_to hike_path(@hike), notice: "Événement créé avec succès."
    else
      puts @hike.errors.full_messages
      render :new, status: :unprocessable_entity
    end
  end

  def edit
    @hike = Hike.find(params[:id])
  end

  def update
    @hike = Hike.find(params[:id])
    Rails.logger.info "PARAMS HIKE: #{params[:hike].inspect}"

    attributes = hike_params
    # Assigner des photos remplacerait celles du carrousel : on les ajoute après
    new_carousel_photos = attributes.delete(:carousel_photos)

    if @hike.update(attributes)
      remove_carousel_photos
      @hike.carousel_photos.attach(new_carousel_photos) if new_carousel_photos.present?
      redirect_to hike_path(@hike), notice: "La randonnée a bien été mise à jour."
    else
      render :edit, status: :unprocessable_entity
    end
  end

  def destroy
    @hike = Hike.find(params[:id])
    @hike.destroy
    redirect_to hikes_path, notice: "La randonnée a bien été supprimée."
  end

  private

  # Photos cochées dans le formulaire, supprimées avec les autres modifications (admin only)
  def remove_carousel_photos
    return unless current_user.admin?

    @hike.carousel_photos.attachments.where(id: params[:remove_carousel_photo_ids]).each(&:purge)
  end

  def hike_params
    permitted = params.require(:hike).permit(
      :title,
      :location,
      :description,
      :date,
      :time,
      :end_date,
      :price,
      :photo,
      carousel_photos: []
    )

    # ✅ Normalise : peut être [""] ou "" ou nil ou un fichier
    if permitted.key?(:carousel_photos)
      files = Array.wrap(permitted[:carousel_photos]).reject(&:blank?)

      if files.empty?
        permitted.delete(:carousel_photos) # => Rails ne touche pas aux photos existantes
      else
        permitted[:carousel_photos] = files
      end
    end

    permitted
  end
end
