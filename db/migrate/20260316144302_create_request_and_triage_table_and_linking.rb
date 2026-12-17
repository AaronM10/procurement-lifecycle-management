class CreateRequestAndTriageTableAndLinking < ActiveRecord::Migration[8.0]
  def change
    create_enum :requirement, ["Goods", "Services", "GoodsAndServices"]
    create_enum :status_requests, ["Recieved", "TriageStarted",
     "AwaitingAgreement","AwaitingVendor","CreatingContract","Complete"]
    

    create_table :requests do |t|
      t.integer :requester_id
      t.integer :procurement_team_id
      t.string :department_name
      t.integer :budget_value
      t.string :cost_code
      t.boolean :budget_approved 
      t.integer :estimated_procurement_value
      t.enum :requirement_type ,enum_type: "requirement", default: "Goods"
      t.string :description
      t.string :known_providers
      t.datetime :date_required_by
      t.boolean :is_renewal
      t.integer :previous_tier 
      t.string :social_and_sustianability
      t.string :key_information
      t.datetime :date_submitted 
      t.enum :status ,enum_type: "status_requests"
    end
    create_enum :procurement_route, ["FullTender", "DirectAward",
        "FutherCompetition","APJ","RFQ","SupplierLists"]
    
    create_table :triages do |t|
      t.integer :request_id
      t.integer :risk_tier
      t.enum :procurement_route,enum_type: "procurement_route"
      t.string :risk_reason
      t.boolean :buy
      t.string :buy_not_buy_reason
      t.datetime :date_started
      t.datetime :date_completed
    end
  end
end
