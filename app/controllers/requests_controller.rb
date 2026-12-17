class RequestsController < ApplicationController
    before_action :set_request, only: [:show, :edit, :update, :destroy]

    #Authnetication of user 
    before_action :authenticate_user!
    load_and_authorize_resource
    # GET /requests
    def index 

      #Page number helps limit the amount of data fetched
      @page_number = (params[:page] || 0).to_i
      #If user attempts to go below 0 or past the records possible then it goes backt to the str=arting page
      if @page_number < 0 
        @page_number = 0
      end
      #Fetches the 10 requests for a certain page, offsets it by 10 which is how many each page gets
      if current_user.role_admin?
        #Checks how many requests are available for an admin first. So if there were 87 requests only 9 pages are needed
        if (@page_number * 10 > Request.all.size)
          @page_number = 0
        end
        @requests = Request.all
            .limit(10)
            .offset(@page_number * 10)
      elsif current_user.role_procurement?
        if (@page_number * 10 > Request.where(procurement_team_id: current_user.id).size)
          @page_number = 0
        end
        @requests = Request.includes(:requester, :procurement_member)
            .where(procurement_team_id: current_user.id)
            .limit(10)
            .offset(@page_number * 10)
      else 
        #Checks how many are available to that user (less than admin)
        if (@page_number * 10 > Request.includes(:requester, :procurement_member)
            .where(requester_id: current_user.id)
            .or(Request.where(procurement_team_id: current_user.id)).size)
          @page_number = 0
        end
        @requests = Request.includes(:requester, :procurement_member)
            .where(requester_id: current_user.id)
            .or(Request.where(procurement_team_id: current_user.id))
            .limit(10)
            .offset(@page_number * 10)
      end
    end

    # GET /requests/1
    def show

      #Won't allow a reqeuster to view other requesters requests, allows for admins/procurement to view
      unless @request.requester&.id == current_user.id || can?(:manage, Request)
        redirect_to requests_path, alert: 'You do not have permission to view this request'
        return
      end
      # Fetch related triage and agreement if they exist
      if @request.triage.present?
        @triage = @request.triage
      end
      if @request.agreement.present?
        @agreement = @request.agreement
      end
    end

    # GET /requests/new
    def new
      @request = Request.new
      
    end

    # GET /requests/1/edit
    def edit
    end

    # POST /requests
    def create
     
      @request = Request.new(request_params)
      @request.status = "Recieved"
      #Default value as no user has an id of nil
      @request.procurement_team_id = nil
      @request.requester = current_user
      @request.date_submitted = Time.now
      if @request.save
        
        #If @request it will show the request details 
        #requests_path goes back to the main screen
        redirect_to requests_path, notice: "Request was successfully created."
      else
        render :new, status: :unprocessable_entity
      end
    end

    # PATCH/PUT /requests/1
    def update
      if @request.update(request_params)
        redirect_to requests_path, notice: "Request was successfully updated.", status: :see_other
      else
        render :edit, status: :unprocessable_entity
      end
    end

    # DELETE /requests/1
    def destroy
      @request.destroy!
      redirect_to requests_path, notice: "Request was successfully destroyed.", status: :see_other
    end

    # POST /requests/search
    def search

      #Stores search parameters (for going through each page)
      if params[:search].present?
        session[:search_params] = params[:search].permit(:status, :title)
      end

      search_params = session[:search_params] || {}

      @page_number = (params[:page] || 0).to_i
      @status = search_params[:status]
      @title = search_params[:title]

      if @page_number < 0 
        @page_number = 0
      end


      #Optional searches. For example the first two are for fetching dependent on status and title
      @requests = @requests.where(status: @status) if @status.present?
      @requests = @requests.where("title ILIKE ?", "%#{@title}%") if @title.present?
      #Needs to check if their not an admin, if they aren't it will only get requests related to the user
      if current_user.role_procurement?
        if (@page_number * 10 > Request.where(procurement_team_id: current_user.id).size)
          @page_number = 0
        end
        @requests = @requests.where(procurement_team_id: current_user.id)
          .limit(10)
          .offset(@page_number * 10)
      elsif !current_user.role_admin?
        if (@page_number * 10 > Request.includes(:requester, :procurement_member)
            .where(requester_id: current_user.id)
            .or(Request.where(procurement_team_id: current_user.id)).size)
          @page_number = 0
        end
        @requests = @requests.where(requester_id: current_user.id).or(@requests.where(procurement_team_id: current_user.id))
          .limit(10)
          .offset(@page_number * 10)
      end

      render :index
    end


    private
      # Use callbacks to share common setup or constraints between actions.
      def set_request
        @request = Request.find(params.expect(:id))
      end

      # Only allow a list of trusted parameters through.
      def request_params
        params.expect(request: [
          :budget_approved,
          :budget_value,
          :cost_code,
          :date_required_by,
          :date_submitted,
          :department_name,
          :title,
          :estimated_procurement_value,
          :is_renewal,
          :key_information,
          :known_providers,
          :previous_tier,
          :requirement_type,
          :social_value_and_sustainability,
          :status,
          :procurement_team_id
        ])
      end
end
