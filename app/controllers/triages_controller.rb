class TriagesController < ApplicationController
    before_action :set_request
    before_action :set_triage, only: [:edit, :update, :destroy]
    # before_action :authenticate_user!
    # load_and_authorize_resource :request
    # load_and_authorize_resource :triage, through: :request

    # SHOW, no method as included in request show page

    # GET /requests/:request_id/triage/new
    def new
      if @request.triage.present?
        redirect_to request_path(@request), alert: "Request has already been triaged." and return
      end
      @triage = @request.build_triage # Triage.new but with request_id already set
      @triage.risk_tier = params[:risk_tier] if params[:risk_tier].present?
      @risk_tier_notice = risk_tier_notice if params[:risk_tier].present?
    end
    
    # POST /requests/:request_id/triage
    def create
      @triage = @request.build_triage(triage_params)
      @triage.date_completed = Time.now
      if @triage.save
        @request.update(status: "AwaitingAgreement")
        redirect_to request_path(@request), notice: "Request successfully triaged."
      else
        render :new, status: :unprocessable_entity
      end
    end

    # GET /requests/:request_id/triage/edit
    def edit
      @triage.risk_tier = params[:risk_tier] if params[:risk_tier].present?
      @risk_tier_notice = risk_tier_notice if params[:risk_tier].present?
    end

    # PATCH/PUT /requests/:request_id/triage
    def update
      if @triage.update(triage_params)
        redirect_to request_path(@request), notice: "Triage was successfully updated.", status: :see_other
      else
        render :edit, status: :unprocessable_entity
      end
    end

    # DELETE /requests/:request_id/triage
    def destroy
      @triage.destroy!
      redirect_to request_path(@request), notice: "Triage was successfully destroyed.", status: :see_other
    end

    private
      def set_request
        @request = Request.find(params[:request_id])
      end

      def set_triage
        @triage = @request.triage
      end

      # Only allow a list of trusted parameters through.
      def triage_params
        params.expect(triage: [
          :risk_tier,
          :procurement_route,
          :risk_reason,
          :buy,
          :buy_not_buy_reason
        ])
      end

      def risk_tier_notice
        risk_tier = Request::RISK_TIERS.to_h.invert[params[:risk_tier].to_i] || "Tier #{params[:risk_tier]}"
        "Calculated risk tier applied: #{risk_tier}"
      end
end
