class ContractsController < ApplicationController
  before_action :set_request, except: [:index]
  before_action :set_contract, only: [:show, :edit, :update]

  def show
  end

  # GET /contracts
  def index 
    #Page number helps limit the amount of data fetched
    @page_number = (params[:page] || 0).to_i
    #If user attempts to go below 0 or past the records possible then it goes back to the starting page
    if @page_number < 0
      @page_number = 0
    elsif (@page_number * 10 > Contract.all.size)
      @page_number = 0
    end
    #10 contracts per page
    @contracts = Contract
        .includes(:request, :vendor)
        .limit(10)
        .offset(@page_number * 10)
  end

  # GET /requests/:request_id/contract/new
  def new
    @triage = @request.triage
    @agreement = @request.agreement
    if @triage.nil? || @agreement.nil?
      redirect_to request_path(@request), alert: "Request must have a triage and agreement before creating a contract." and return
    end
    if @request.contract.present?
      redirect_to request_path(@request), alert: "Request already has a contract." and return
    end
    @contract = @request.build_contract

    # Autofill contract fields based on the request, triage, and agreement
    @contract.title = @request.title
    @contract.description = @request.key_information # TODO Is this the correct field to autocomplete from?
    @contract.social_and_sustianability = @request.social_value_and_sustainability
    @contract.tier = @triage.risk_tier
    @contract.start_date = @agreement.timeline_start
    @contract.end_date = @agreement.timeline_end
  end
  
  # POST /requests/:request_id/contract
  def create
    @contract = @request.build_contract(contract_params)
    @contract.date_last_checked = Date.today
    if @contract.save
      @request.update(status: "Complete",date_completed: Time.now)
      redirect_to request_contract_path(@request), notice: "Contract was sucessfully added."
    else
      render :new, status: :unprocessable_content
    end
  end

  # GET /requests/:request_id/contract/edit
  def edit
  end

  # PATCH/PUT /requests/:request_id/contract
  def update
    if @contract.update(contract_params)
      redirect_to request_contract_path(@request), notice: "Contract was successfully updated.", status: :see_other
    else
      render :edit, status: :unprocessable_content
    end
  end

  private
    def set_request
      @request = Request.find(params[:request_id])
    end

    def set_contract
      @contract = @request.contract
    end

    # Only allow a list of trusted parameters through.
    def contract_params
      params.expect(contract: [
        :cost,
        :date_last_checked,
        :description,
        :end_date,
        :signed,
        :signing_date,
        :social_and_sustianability,
        :start_date,
        :tier,
        :title,
        :vendor_id
      ])
    end
end
