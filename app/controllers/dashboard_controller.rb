class DashboardController < ApplicationController

  before_action :authenticate_user!
  before_action :set_page_params, only: [:admin, :procurement]

  def index
    redirect_to after_sign_in_path_for(current_user)
  end

  def procurement
    authorize! :read, :procurement_dashboard

    # Navigation details    
    @navigation = ["All Requests", "My Assignments", "Awaiting Vendor", "Contracts"]

    # Calculate Procurement Metrics
    @total_assigned = Request.where(procurement_team_id: current_user.id).count
    @triage_started = Request.where(procurement_team_id: current_user.id, status: "TriageStarted").count
    @awaiting_agreement = Request.where(procurement_team_id: current_user.id, status: "AwaitingAgreement").count
    @awaiting_vendor = Request.where(procurement_team_id: current_user.id, status: "AwaitingVendor").count
    @completed_assigned = Request.where(procurement_team_id: current_user.id, status: "Complete").count
    @urgent_triage_requests = Request.includes(:requester)
      .where(procurement_team_id: current_user.id, status: ["Recieved", "TriageStarted"])
      .order(estimated_procurement_value: :desc, date_submitted: :asc)
      .limit(5)
    @urgent_triage_count = Request.where(procurement_team_id: current_user.id, status: ["Recieved", "TriageStarted"]).count

    # Load requests for procurement dashboard, using page number
    if (@page_number * 10 > Request.includes(:requester, :procurement_member)
        .where(procurement_team_id: current_user.id).size)
      @page_number = 0
    end

    @requests = Request.includes(:requester, :procurement_member)
      .where(procurement_team_id: current_user.id)
      .limit(10)
      .offset(@page_number * 10)
            
    # Add search query
    if @queryParams.present?
      @requests = @requests.where("requests.title ILIKE ?", "%#{@queryParams}%")
    end

    render :procurement
  end

  def admin
    authorize! :read, :admin_dashboard

    # Navigation details
    @navigation = ["Users", "System Metrics", "All Requests", "Reports"]

    # Calculate Admin Metrics
    @total_users = User.count
    @total_requests = Request.count
    @completed_requests = Request.where(status: "Complete").count
    @open_requests = Request.where.not(status: "Complete").count
    @urgent_triage_requests = Request.includes(:requester)
      .where(status: ["Recieved", "TriageStarted"])
      .order(estimated_procurement_value: :desc, date_submitted: :asc)
      .limit(5)
    @urgent_triage_count = Request.where(status: ["Recieved", "TriageStarted"]).count

    # Load admin requests, using page number
    if (@page_number * 10 > Request.all.size)
        @page_number = 0
    end
    @requests = Request.all
      .limit(10)
      .offset(@page_number * 10)
    
    @request_count = Request.count
    
    #For the KPIS of contract (just year here, there are more)
    @getting_average_days_by_year_array = Request.getting_average_days_for_year(Time.current.year)
    @getting_average_days_by_year_overall = Request.getting_average_days_for_year(Time.current.year)[1]

    #For the KPIS of triage (just year here, there are more)
    @getting_average_days_by_year_array_triage = Triage.getting_average_days_for_year(Time.current.year)
    @getting_average_days_by_year_overall_triage = Triage.getting_average_days_for_year(Time.current.year)[1]
    

    # Add search query
    if @queryParams.present?
      @requests = @requests.where("requests.title ILIKE ?", "%#{@queryParams}%")
    end
    render :admin
  end

  private

  def set_page_params
    # Get page parameters to display correct page of requests for table
    @page_number = [params[:page].to_i, 1].max

    # Get query parameters to filter requests for table
    @queryParams = params[:query].to_s.strip

    # Calculate requests to be displayed to user based on page and query parameters
    @path = "home dashboard".split(" ") # Default page path for breadcrumbs
  end
end
