# == Schema Information
#
# Table name: triages
#
#  id                 :bigint           not null, primary key
#  buy                :boolean
#  buy_not_buy_reason :string
#  date_completed     :datetime
#  date_started       :datetime
#  procurement_route  :enum
#  risk_reason        :string
#  risk_tier          :integer
#  request_id         :integer
#
class Triage < ApplicationRecord

  after_update :if_triage_has_been_completed

  enum :procurement_route, { FullTender: "FullTender", DirectAward: "DirectAward", 
  FurtherCompetition: "FurtherCompetition", APJ: "APJ", RFQ: "RFQ", SupplierLists: "SupplierLists" }

  #Links triage to the initial request
  belongs_to :request, foreign_key: "request_id"

  # Validation
  validates :risk_tier, numericality: { only_integer: true, greater_than_or_equal_to: 1, less_than_or_equal_to: 3 }
  validates :procurement_route, presence: true

  def self.getting_average_days
    result = Triage.where("date_started IS NOT NULL AND triages.date_completed IS NOT NULL").map do |triage|{
      date_started: triage.date_started,
      date_completed: triage.date_completed
    }  
    end
    if result.length != 0
      total_days = 0
      result.each do |triage|
        difference = triage[:date_completed] - triage[:date_started]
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
    triages = Triage.joins(:request)
      .where(requests: { procurement_team_id: user_id })
      .where("date_started IS NOT NULL AND triages.date_completed IS NOT NULL")

    result = triages.map do |triage|{
      date_started: triage.date_started,
      date_completed: triage.date_completed
    }  
    end

    if result.length != 0
      total_days = 0
      result.each do |triage|
        difference = triage[:date_completed] - triage[:date_started]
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

    triages = Triage.joins(:request)
      .where("EXTRACT(MONTH FROM date_started) = ? AND EXTRACT(YEAR FROM date_started) = ?", month, year)
      .where("date_started IS NOT NULL AND triages.date_completed IS NOT NULL")
    
    if user_id != 0
      triages = triages.where(requests: { procurement_team_id: user_id })
    end
    
    result = triages.map do |triage|{
      date_started: triage.date_started,
      date_completed: triage.date_completed
    } 
    end

    if result.length != 0
      total_days = 0
      result.each do |triage|
        difference = triage[:date_completed] - triage[:date_started]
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

  #Only updates the date completed when all data has been filled in except for itself. No updating after this
  def if_triage_has_been_completed

    all_present_but_date_completed = buy.present? &&
              buy_not_buy_reason.present? &&
              !date_completed.present? &&
              date_started.present? &&
              procurement_route.present? &&
              risk_reason.present? &&
              risk_tier.present?

    if all_present_but_date_completed
      update(date_completed: Time.now)
    end
  end

end
