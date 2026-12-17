class VendorsController < ApplicationController
    before_action :set_vendor, only: [:show, :edit, :update, :destroy]
    before_action :authenticate_user!
    load_and_authorize_resource

    # GET /vendors
    def index 
      #Page number helps limit the amount of data fetched
      @page_number = (params[:page] || 0).to_i
      #If vendor attempts to go below 0 or past the records possible then it goes back to the starting page
      if @page_number < 0 
        @page_number = 0
      elsif (@page_number * 10 > Vendor.all.size)
        @page_number = 0
      end
      #Fetches the 10 vendors for a certain page, offsets it by 10 which is how many each page gets
      @vendors = Vendor
          .limit(10)
          .offset(@page_number * 10)
    end

    # GET /vendors/1
    def show
    end

    # GET /vendors/new
    def new
      @vendor = Vendor.new
    end

    # GET /vendors/1/edit
    def edit
    end

    # POST /vendors
    def create
      @vendor = Vendor.new(vendor_params)
      if @vendor.save
        redirect_to vendors_path, notice: "Vendor was successfully created."
      else
        render :new, status: :unprocessable_content
      end
    end

    # PATCH/PUT /vendors/1
    def update
      if @vendor.update(vendor_params)
        redirect_to vendors_path, notice: "Vendor was successfully updated.", status: :see_other
      else
        render :edit, status: :unprocessable_content
      end
    end

    # DELETE /vendors/1
    def destroy
      @vendor.destroy!
      redirect_to vendors_path, notice: "Vendor was successfully destroyed.", status: :see_other
    end

    private
      # Use callbacks to share common setup or constraints between actions.
      def set_vendor
        @vendor = Vendor.find(params.expect(:id))
      end

      # Only allow a list of trusted parameters through.
      def vendor_params
        params.expect(vendor: [
          :address,
          :category,
          :description,
          :email,
          :name,
          :phone_number
        ])
      end
end
