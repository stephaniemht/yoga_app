class SitemapsController < ApplicationController
  skip_before_action :authenticate_user!

  def show
    @courses = Course.where(suspended: [false, nil]).order(:id)
    @hikes = Hike.order(:date)
  end
end
