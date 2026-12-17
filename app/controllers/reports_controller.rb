class ReportsController < ApplicationController
  DATA_SOURCES = {
    "requests" => "Requests",
    "contracts" => "Contracts",
    "vendors" => "Vendors",
    "users" => "Users"
  }.freeze

  before_action :authenticate_user!
  before_action :authorize_reports_access!

  def index
    @available_sources = available_sources
    @selected_source = selected_source
    @report_filters = report_filter_params

    @request_scope = current_user.role_procurement? ? Request.where(procurement_team_id: current_user.id) : Request.all
    @contract_scope = current_user.role_procurement? ? Contract.joins(:request).where(requests: { procurement_team_id: current_user.id }) : Contract.all

    @report_result = build_report_result

    respond_to do |format|
      format.html
      format.csv do
        send_data report_csv,
          filename: report_filename,
          type: "text/csv; charset=utf-8",
          disposition: "attachment"
      end
    end
  end

  private

  def authorize_reports_access!
    authorize! :read, :reports
  end

  def available_sources
    DATA_SOURCES.except(*(current_user.role_admin? ? [] : ["users"]))
  end

  def selected_source
    source = params[:source].to_s
    @available_sources.key?(source) ? source : @available_sources.keys.first
  end

  def report_filter_params
    params.permit(
      :format,
      :source,
      :query,
      :status,
      :requirement_type,
      :department,
      :date_from,
      :date_to,
      :category,
      :role,
      :tier,
      :signed
    ).except(:format, :source).to_h.transform_values(&:presence)
  end

  def build_report_result(limit: 25)
    case @selected_source
    when "contracts"
      contract_report_result(limit: limit)
    when "vendors"
      vendor_report_result(limit: limit)
    when "users"
      user_report_result(limit: limit)
    else
      request_report_result(limit: limit)
    end
  end

  def request_report_result(limit:)
    scope = filtered_request_scope
    {
      title: "Request Report",
      count: scope.count,
      columns: ["Reference", "Title", "Department", "Status", "Requirement", "Submitted", "Estimated Value"],
      rows: apply_report_limit(scope.includes(:requester).order(date_submitted: :desc), limit).map do |request|
        request_date = request.date_submitted
        {
          path: request_path(request),
          values: [
            request_reference(request),
            request.title.presence || "Untitled request",
            request.department_name.presence || "Not provided",
            request.status.to_s.titleize,
            request.requirement_type.to_s.titleize,
            format_report_date(request_date),
            helpers.number_to_currency(request.estimated_procurement_value.to_i, unit: "£", precision: 0)
          ]
        }
      end
    }
  end

  def contract_report_result(limit:)
    scope = filtered_contract_scope
    {
      title: "Contract Report",
      count: scope.count,
      columns: ["Title", "Request", "Vendor", "Tier", "Signed", "Start Date", "Cost"],
      rows: apply_report_limit(scope.includes(:request, :vendor).order(start_date: :desc), limit).map do |contract|
        {
          path: request_contract_path(contract.request),
          values: [
            contract.title.presence || "Untitled contract",
            contract.request&.title.presence || "Request unavailable",
            contract.vendor&.name.presence || "Vendor unavailable",
            contract.tier.presence || "Not set",
            contract.signed? ? "Signed" : "Unsigned",
            format_report_date(contract.start_date),
            helpers.number_to_currency(contract.cost.to_i, unit: "£", precision: 0)
          ]
        }
      end
    }
  end

  def vendor_report_result(limit:)
    scope = filtered_vendor_scope
    {
      title: "Vendor Report",
      count: scope.count,
      columns: ["Name", "Category", "Email", "Phone", "Address"],
      rows: apply_report_limit(scope.order(:name), limit).map do |vendor|
        {
          path: vendor_path(vendor),
          values: [
            vendor.name.presence || "Unnamed vendor",
            vendor.category.to_s.titleize,
            vendor.email.presence || "Not provided",
            vendor.phone_number.presence || "Not provided",
            vendor.address.presence || "Not provided"
          ]
        }
      end
    }
  end

  def user_report_result(limit:)
    scope = filtered_user_scope
    {
      title: "User Report",
      count: scope.count,
      columns: ["Name", "Email", "Username", "Role", "Department Code"],
      rows: apply_report_limit(scope.order(:surname, :forename), limit).map do |user|
        {
          path: user_path(user),
          values: [
            [user.forename, user.surname].compact.join(" ").presence || "Name not provided",
            user.email,
            user.username.presence || "Manual account",
            user.role,
            user.ou.presence || "Not provided"
          ]
        }
      end
    }
  end

  def apply_report_limit(scope, limit)
    limit.present? ? scope.limit(limit) : scope
  end

  def filtered_request_scope
    scope = @request_scope
    scope = scope.where(status: @report_filters["status"]) if @report_filters["status"].present?
    scope = scope.where(requirement_type: @report_filters["requirement_type"]) if @report_filters["requirement_type"].present?
    scope = scope.where(department_name: @report_filters["department"]) if @report_filters["department"].present?
    scope = apply_date_range(scope, :date_submitted)

    if @report_filters["query"].present?
      query = wildcard_query(@report_filters["query"])
      scope = scope.where(
        "LOWER(requests.title) LIKE :query OR LOWER(requests.key_information) LIKE :query OR LOWER(requests.department_name) LIKE :query",
        query: query
      )
    end

    scope
  end

  def filtered_contract_scope
    scope = @contract_scope
    scope = scope.where(tier: @report_filters["tier"]) if @report_filters["tier"].present?
    scope = scope.where(signed: @report_filters["signed"]) if @report_filters["signed"].present?
    scope = apply_date_range(scope, :start_date)

    if @report_filters["query"].present?
      query = wildcard_query(@report_filters["query"])
      scope = scope.where("LOWER(contracts.title) LIKE :query OR LOWER(contracts.description) LIKE :query", query: query)
    end

    scope
  end

  def filtered_vendor_scope
    scope = Vendor.all
    scope = scope.where(category: @report_filters["category"]) if @report_filters["category"].present?

    if @report_filters["query"].present?
      query = wildcard_query(@report_filters["query"])
      scope = scope.where(
        "LOWER(vendors.name) LIKE :query OR LOWER(vendors.description) LIKE :query OR LOWER(vendors.email) LIKE :query",
        query: query
      )
    end

    scope
  end

  def filtered_user_scope
    scope = User.all
    scope = scope.where(role: @report_filters["role"]) if @report_filters["role"].present?

    if @report_filters["query"].present?
      query = wildcard_query(@report_filters["query"])
      scope = scope.where(
        "LOWER(users.forename) LIKE :query OR LOWER(users.surname) LIKE :query OR LOWER(users.email) LIKE :query OR LOWER(users.username) LIKE :query",
        query: query
      )
    end

    scope
  end

  def apply_date_range(scope, column)
    from_date = parse_date(@report_filters["date_from"])
    to_date = parse_date(@report_filters["date_to"])
    scope = scope.where(column => from_date.beginning_of_day..) if from_date
    scope = scope.where(column => ..to_date.end_of_day) if to_date
    scope
  end

  def parse_date(value)
    Date.parse(value.to_s)
  rescue ArgumentError, TypeError
    nil
  end

  def wildcard_query(value)
    "%#{ActiveRecord::Base.sanitize_sql_like(value.to_s.downcase.strip)}%"
  end

  def request_reference(request)
    request_date = request.date_submitted || Time.current
    "REQ-#{request_date.year}-#{request.id.to_s.rjust(3, '0')}"
  end

  def format_report_date(value)
    value.present? ? value.to_date.to_fs(:long) : "Not provided"
  end

  def report_csv
    result = build_report_result(limit: nil)
    rows = [result[:columns]] + result[:rows].map { |row| row[:values] }

    rows.map { |row| csv_line(row) }.join
  end

  def report_filename
    "#{@selected_source}-report-#{Time.zone.today.iso8601}.csv"
  end

  def csv_line(values)
    values.map { |value| csv_cell(value) }.join(",") + "\n"
  end

  def csv_cell(value)
    cell = value.to_s
    escaped = cell.gsub('"', '""')
    escaped.match?(/[",\r\n]/) ? "\"#{escaped}\"" : escaped
  end
end
