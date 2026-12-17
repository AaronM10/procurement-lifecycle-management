# == Schema Information
#
# Table name: agreements
#
#  id                    :bigint           not null, primary key
#  approved_by_requester :boolean
#  budget                :integer
#  date_agreed           :datetime
#  procurement_route     :enum
#  risks                 :string
#  timeline_end          :datetime
#  timeline_start        :datetime
#  request_id            :integer
#
class Agreement < ApplicationRecord
  enum :procurement_route, { FullTender: "FullTender", DirectAward: "DirectAward", 
    FurtherCompetition: "FurtherCompetition", APJ: "APJ", RFQ: "RFQ", SupplierLists: "SupplierLists" }

  #Links agreement to request
  belongs_to :request, foreign_key: "request_id"

  # Validation
  validates :budget, numericality: { greater_than_or_equal_to: 0 }
  validates :procurement_route, presence: true
  validates :timeline_start, comparison: {greater_than_or_equal_to: Date.today, message: "cannot be before today" }
  validates :timeline_end, comparison: {greater_than: :timeline_start, message: "must be after Timeline start" }
end
