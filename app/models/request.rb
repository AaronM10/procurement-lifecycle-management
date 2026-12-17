# == Schema Information
#
# Table name: requests
#
#  id                              :bigint           not null, primary key
#  budget_approved                 :boolean
#  budget_value                    :integer
#  cost_code                       :string
#  date_completed                  :datetime
#  date_required_by                :datetime
#  date_submitted                  :datetime
#  department_name                 :string
#  estimated_procurement_value     :integer
#  is_renewal                      :boolean
#  key_information                 :string
#  known_providers                 :string
#  previous_tier                   :integer
#  requirement_type                :enum             default("Goods")
#  social_value_and_sustainability :string
#  status                          :enum
#  title                           :string
#  procurement_team_id             :integer
#  requester_id                    :integer
#
class Request < ApplicationRecord

  after_create :sending_admin_email_about_new_request
  after_update :sending_procurement_member_assignment, :automated_email_to_requester_for_update_on_request
  after_commit :building_triage_when_procurement_is_assigned, on: :update

  enum :requirement_type, { Goods: "Goods", Services: "Services", GoodsAndServices: "GoodsAndServices" },  prefix: false
  enum :status, { Recieved: "Recieved", TriageStarted: "TriageStarted", AwaitingAgreement: "AwaitingAgreement",
     AwaitingVendor: "AwaitingVendor", CreatingContract: "CreatingContract", Complete: "Complete" }

  RISK_TIERS = [
    ["Tier 1: Strategic / High-Risk", 1],
    ["Tier 2: Tactical / Medium-Risk", 2],
    ["Tier 3: Functional / Low-Risk", 3]
  ].freeze

  DEPARTMENT_OPTIONS = [
    "DDS Disability and Dyslexia Support Service",
    "CAS Careers and Employability Service",
    "OPH Ophthalmology and Orthoptics",
    "BIS School of Biosciences",
    "HAR Population Health",
    "NEU Neuroscience",
    "SMP School of Medicine and Population Health",
    "PSY School of Psychology",
    "NUL Null Department",
    "NUF Null Faculty",
    "MPS School of Mathematical and Physical Sciences",
    "EGH School of English",
    "ELT English Language Teaching Centre",
    "LTS Student Administration and Academic Affairs",
    "HUR Human Resources",
    "CIC IT Services",
    "CMB School of Chemical, Materials and Biological Engineering",
    "FCE Faculty of Engineering",
    "ESM Engineering and Maintenance",
    "AQU Biological Services Aquarium",
    "CIT CITY College, Thessaloniki",
    "SSG Student Experience and Support",
    "USP Sport and Physical Activity",
    "FCS Faculty of Social Sciences",
    "CAH Central Apprenticeship Hub",
    "ALS Student and Academic Services",
    "TRN Transport Services",
    "PUB City, Culture and Public Engagement",
    "COM School of Computer Science",
    "MEE Multidisciplinary Engineering Education",
    "SLW School of Law",
    "FCP Faculty of Science",
    "FCM Faculty of Health",
    "CLM Clinical Medicine",
    "HCS Human Communication Sciences",
    "MAC School of Mechanical, Aerospace and Civil Engineering",
    "ELE School of Electrical and Electronic Engineering",
    "RIS Research, Partnerships and Innovation",
    "HES School of Allied Health Professions, Pharmacy, Nursing and Midwifery",
    "HPH School of History, Philosophy and Digital Humanities",
    "USU Students' Union",
    "UHS Health Service",
    "FIN Finance",
    "ACC Accommodation and Commercial Services",
    "SIL Global Engagement",
    "SDE Education Development Services",
    "NUR Nursing and Midwifery",
    "SIC Sheffield International College",
    "COU Student Mental Health, Counselling and Therapies Service",
    "SSW Student Health, Wellbeing and Support",
    "FEN Faculty of Engineering Central Services",
    "SES Security Services",
    "DRA Performance Venues",
    "CHA Belief, No Belief and Religious Life Centre",
    "SAF Health and Safety",
    "PRS Property, Strategy and Business Support",
    "RAO Marketing, Admissions, Recruitment and Communications",
    "EFF Estates and Facilities Management Finance",
    "EST Estates and Facilities Management",
    "VCO Office of the President and Vice-Chancellor",
    "COR Campus Services",
    "MGT Management School",
    "LIB Library",
    "PRI Print and Creative Services",
    "USH SUEL Limited",
    "ECN School of Economics",
    "ALU Campaigns and Alumni Relations",
    "EPG Epi Genesys Limited",
    "STS Unicus Sheffield Limited",
    "DEN School of Clinical Dentistry",
    "TDC National Technician Development Centre",
    "EDS Estates Development",
    "ALA School of Architecture and Landscape",
    "IJC School of Information, Journalism and Communication",
    "EDC School of Education",
    "PBI Strategic Planning and Change",
    "FIL Biological Services Unit",
    "AMI Advanced Manufacturing Research Centre",
    "GPL School of Geography and Planning",
    "FCA Faculty of Arts and Humanities",
    "SPR School of Sociological Studies, Politics and International Relations",
    "LAS School of Languages, Arts and Societies"
  ].freeze

  #Links requester and procurement team member to request
  belongs_to :requester, class_name: "User", foreign_key: "requester_id", optional: true
  belongs_to :procurement_member, class_name: "User", foreign_key: "procurement_team_id", optional: true

  #Links request to triage, agreement and contract
  has_one :triage
  has_one :agreement
  has_one :contract

  scope :recent, -> { order(date_submitted: :desc).limit(5) }
  scope :pending, -> { where(status: 'Pending') }
  scope :approved, -> { where(status: 'Approved') }
  scope :rejected, -> { where(status: 'Rejected') }

  scope :search, ->(query) { where("title ILIKE ?", "%#{query}%") }

  # Validation
  validates :title, :department_name, :requirement_type, :key_information, presence: true
  validates :requester, presence: true, on: :create
  validates :previous_tier, numericality: { only_integer: true, greater_than_or_equal_to: 1, less_than_or_equal_to: 3 }, allow_nil: true
  validates :date_required_by, comparison: {greater_than_or_equal_to: Date.today, message: "cannot be before today" }
  validates :budget_value, :estimated_procurement_value, numericality: { greater_than_or_equal_to: 0 }
  validates :social_value_and_sustainability, length: { in: 5..1000 }

  def self.getting_average_days
    result = Request.where("date_submitted IS NOT NULL AND date_completed IS NOT NULL").map do |request|{
      date_submitted: request.date_submitted,
      date_completed: request.date_completed
    }  
    end
    if result.length != 0
      total_days = 0
      result.each do |request|
        difference = request[:date_completed] - request[:date_submitted]
        difference_days = (difference / 1.day).round(2)
        total_days += difference_days
      end
      average_days = (total_days / result.length)
      return average_days
    end
    return 0
  end

  #Getting average for a certain procurement member
  def self.getting_average_days_for_procurement(user_id)
    requests = Request
      .where(procurement_team_id: user_id )
      .where("date_submitted IS NOT NULL AND date_completed IS NOT NULL")

    result = requests.map do |request|{
      date_submitted: request.date_submitted,
      date_completed: request.date_completed
    }  
    end

    if result.length != 0
      total_days = 0
      result.each do |request|
        difference = request[:date_completed] - request[:date_submitted]
        difference_days = (difference / 1.day).round(2)
        total_days += difference_days
      end
      average_days = (total_days / result.length)
      return average_days
    end
    return 0
  end

  #Based off the month it started ins
  def self.getting_average_days_by_month(month,year,user_id = 0)

    requests = Request
      .where("EXTRACT(MONTH FROM date_submitted) = ? AND EXTRACT(YEAR FROM date_submitted) = ?", month, year)
      .where("date_submitted IS NOT NULL AND date_completed IS NOT NULL")
    
    if user_id != 0
      requests = requests.where(procurement_team_id: user_id )
    end
    
    result = requests.map do |request| {
      date_submitted: request.date_submitted,
      date_completed: request.date_completed
    } 
    end

    if result.length != 0
      total_days = 0
      result.each do |request|
        difference = request[:date_completed] - request[:date_submitted]
        difference_days = (difference / 1.day).round(2)
        total_days += difference_days
      end
      average_days = (total_days / result.length)
      return average_days
    end
    return 0
  end

  #Returns the average days in each month and also reaturns the average across the year
  #May need some optimaisation though as this essentially performs 12 queries
  def self.getting_average_days_for_year(year,user_id=0)
    
    #Gets each average of the month in a year
    results = []
    for month in 1..12
      results.append(self.getting_average_days_by_month(month,year,user_id))
    end
    
    #Getting the number of times the value is greater than 0 
    number_of_months = 0
    results.each do |result|
      if result != 0
        number_of_months += 1
      end
    end
    
    year_average = 0
    if number_of_months != 0 
      year_average = (results.sum) / (number_of_months)
    end
    return results, year_average
  end


  private

  def sending_admin_email_about_new_request
      host = Rails.env.production? ? "app.example.com" : "localhost:3000"
      base_url = "http://#{host}/requests"
      RequestsMailer.new_request_email(self, base_url).deliver_now
  end

  def sending_procurement_member_assignment
      if saved_changes.has_key?('procurement_team_id')
         host = Rails.env.production? ? "app.example.com" : "localhost:3000"
         base_url = "http://#{host}/requests"
         procurement_member_email = procurement_member&.email
         RequestsMailer.informing_procurement_email(procurement_member_email,self,base_url).deliver_now
      end
  end

  def automated_email_to_requester_for_update_on_request
      if saved_changes.has_key?('status')
          host = Rails.env.production? ? "app.example.com" : "localhost:3000"
          base_url = "http://#{host}/requests"
          RequestsMailer.request_update_email(self.id, base_url).deliver_now
      end
  end
  
  def building_triage_when_procurement_is_assigned
    if procurement_team_id.present? && triage.nil?
      create_triage(risk_tier: 3, date_started: Time.now, procurement_route: "FullTender")
      #Updates the status and starts the date started for KPI
      update(status: "TriageStarted")
    end
  end
end
