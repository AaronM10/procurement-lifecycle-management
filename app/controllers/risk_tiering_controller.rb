class RiskTieringController < ApplicationController
  def new
    @request = Request.find_by(id: params[:request_id])
    @triage_path = triage_path_for(@request) if @request.present?
  end

  def create
    if [params[:data_security], params[:business_continuity], params[:reputational_risk], params[:responsible_procurement], params[:financial_viability]].any?(&:blank?)
      flash.now[:alert] = "Please answer all questions to calculate the risk tier."
      return render :new
    end
    
    risk_tier = calculated_risk_tier
    @risk_tier = risk_tier_label(risk_tier)

    if params[:request_id].present?
      @request = Request.find(params[:request_id])
      @triage_path = triage_path_for(@request, risk_tier: risk_tier)
    end

    render :new
  end

  private

    def calculated_risk_tier
      highest_score = [
        params[:data_security].to_i,
        params[:business_continuity].to_i,
        params[:reputational_risk].to_i,
        params[:responsible_procurement].to_i,
        params[:financial_viability].to_i
      ].max

      return 1 if highest_score == 5
      return 2 if highest_score == 4

      3
    end

    def risk_tier_label(risk_tier)
      Request::RISK_TIERS.to_h.invert[risk_tier] || "Tier #{risk_tier}"
    end

    def triage_path_for(request, risk_tier: nil)
      route_options = risk_tier.present? ? { risk_tier: risk_tier } : {}

      if request.triage.present?
        edit_request_triage_path(request, route_options)
      else
        new_request_triage_path(request, route_options)
      end
    end
end
