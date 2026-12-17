# == Schema Information
#
# Table name: contracts
#
#  id                        :bigint           not null, primary key
#  cost                      :integer
#  date_last_checked         :datetime
#  description               :string
#  end_date                  :datetime
#  signed                    :boolean
#  signing_date              :datetime
#  social_and_sustianability :string
#  start_date                :datetime
#  tier                      :integer
#  title                     :string
#  request_id                :integer
#  vendor_id                 :integer
#
require 'rails_helper'

RSpec.describe Contract, type: :model do
  describe "validations" do
    it "is valid with all fields filled" do
      request = create(:request)
      vendor = create(:vendor)
      expect(build(:contract, request: request, vendor: vendor)).to be_valid
    end

    it "rejects no request" do
      vendor = create(:vendor)
      expect(build(:contract, vendor: vendor)).not_to be_valid
    end

    it "rejects no vendor" do
      request = create(:request)
      expect(build(:contract, request: request)).not_to be_valid
    end

    it "rejects empty title" do
      request = create(:request)
      vendor = create(:vendor)
      contract = build(:contract, request: request, vendor: vendor, title: "")

      expect(contract).not_to be_valid
      expect(contract.errors[:title]).to include("can't be blank")
    end
  end
end
