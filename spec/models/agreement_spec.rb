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
require 'rails_helper'

RSpec.describe Agreement, type: :model do
  describe "validations" do
    it "is valid with all fields filled" do
      request = create(:request)
      expect(build(:agreement, request: request)).to be_valid
    end

    it "rejects no request" do
      expect(build(:agreement)).not_to be_valid
    end

    it "rejects timeline start before today" do
      request = create(:request)
       agreement = build(:agreement, request: request, timeline_start: Date.yesterday)

      expect(agreement).not_to be_valid
      expect(agreement.errors[:timeline_start]).to include("cannot be before today")
    end
  end
end
