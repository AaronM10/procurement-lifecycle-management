class UsersController < ApplicationController
    before_action :set_user, only: [:show, :edit, :update, :destroy]

    before_action :authenticate_user!

    before_action :checking_admin
    # GET /users
    def index 
      #Page number helps limit the amount of data fetched
      @page_number = (params[:page] || 0).to_i
      #If user attempts to go below 0 or past the records possible then it goes back to the starting page
      if @page_number < 0 
        @page_number = 0
      elsif (@page_number * 10 > User.all.size)
        @page_number = 0
      end
      #Fetches the 10 users for a certain page, offsets it by 10 which is how many each page gets
      @users = User
          .limit(10)
          .offset(@page_number * 10)

      @assigned_request_counts = Request
          .where(procurement_team_id: @users.map(&:id))
          .where.not(status: "Complete")
          .group(:procurement_team_id)
          .count
    
    end

    # GET /users/1
    def show
    end

    # GET /users/new
    def new
      @user = User.new
    end

    # GET /users/1/edit
    def edit
    end

    # POST /users
    def create
      @user = User.new(user_params)
      populate_user_from_ldap if @user.username.present?

      if @user.save
        redirect_to users_path, notice: "User was successfully created."
      else
        render :new, status: :unprocessable_entity
      end
    rescue StandardError => e
      @user ||= User.new(user_params)
      @user.errors.add(:username, "could not be found in University LDAP")
      Rails.logger.warn("LDAP lookup failed while creating user: #{e.class}: #{e.message}")
      render :new, status: :unprocessable_entity
    end

    # PATCH/PUT /users/1
    def update
      if @user.update(user_params)
        redirect_to users_path, notice: "User was successfully updated.", status: :see_other
      else
        render :edit, status: :unprocessable_entity
      end
    end

    # DELETE /users/1
    def destroy
      @user.destroy!
      redirect_to users_path, notice: "User was successfully destroyed.", status: :see_other
    end

    private
      # Use callbacks to share common setup or constraints between actions.
      def set_user
        @user = User.find(params.expect(:id))
      end

      # Only allow a list of trusted parameters through.
      def user_params
        params.expect(user: [
          :username,
          :forename,
          :surname,
          :email,
          :password,
          :password_confirmation,
          :role,
        ])
      end

      def populate_user_from_ldap
        @user.get_info_from_ldap
      end

      def checking_admin
        unless current_user.role_admin?
          redirect_to "/403"
        end
      end
end
