class Admin::AnalyticsController < Admin::BaseController
  def show
    @report = Analytics::Report.new(Current.store, days: params[:days] || 30).to_h
  end
end
