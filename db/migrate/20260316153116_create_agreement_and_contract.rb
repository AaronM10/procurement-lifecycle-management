class CreateAgreementAndContract < ActiveRecord::Migration[8.0]
  def change
    create_enum :procurement_route, ["FullTender", "DirectAward",
    "FutherCompetition","APJ","RFQ","SupplierLists"]
    create_table :agreements do |t|
      t.integer :request_id
      t.enum :procurement_route ,enum_type: "procurement_route"
      t.datetime :timeline_start
      t.datetime :timeline_end
      t.integer :budget 
      t.string :risks
      t.boolean :approved_by_requester
      t.datetime :date_agreed
    end

    create_table :contracts do |t|
      t.integer :request_id
      t.integer :vendor_id
      t.string :title
      t.string :description
      t.integer :cost
      t.integer :tier
      t.datetime :start_date
      t.datetime :end_date
      t.string :social_and_sustianability
      t.boolean :signed 
      t.datetime :signing_date
      t.datetime :date_last_checked
    end
  end
end
