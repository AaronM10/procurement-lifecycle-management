class AgreementsController < ApplicationController
    before_action :set_request
    before_action :set_agreement, only: [:edit, :update, :destroy]

    # No show method as included in request show page

    # GET /requests/:request_id/agreement/new
    def new
      if @request.agreement.present?
        redirect_to request_path(@request), alert: "Request already has an agreement." and return
      end
      @agreement = @request.build_agreement
      if @request.triage.present?
        @agreement.procurement_route = @request.triage.procurement_route
      end
    end
    
    # POST /requests/:request_id/agreement
    def create
      @agreement = @request.build_agreement(agreement_params)
      @agreement.date_agreed = Time.now
      if @agreement.save
        @request.update(status: "AwaitingVendor")
        redirect_to request_path(@request), notice: "Agreement was sucessfully added."
      else
        render :new, status: :unprocessable_content
      end
    end

    # GET /requests/:request_id/agreement/edit
    def edit
    end

    # PATCH/PUT /requests/:request_id/agreement
    def update
      if @agreement.update(agreement_params)
        redirect_to request_path(@request), notice: "Agreement was successfully updated.", status: :see_other
      else
        render :edit, status: :unprocessable_content
      end
    end

    # DELETE /requests/:request_id/agreement
    def destroy
      @agreement.destroy!
      redirect_to request_path(@request), notice: "Agreement was successfully destroyed.", status: :see_other
    end

    private
      def set_request
        @request = Request.find(params[:request_id])
      end

      def set_agreement
        @agreement = @request.agreement
      end

      # Only allow a list of trusted parameters through.
      def agreement_params
        params.expect(agreement: [
          :approved_by_requester,
          :budget,
          :procurement_route,
          :risks,
          :timeline_end,
          :timeline_start
        ])
      end
end
  