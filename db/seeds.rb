#Default actual users
seed_password = ENV.fetch("SEED_USER_PASSWORD", "Password1234")

users_to_create = [
  { email: "admin@sheffield.ac.uk", forename: "Admin", surname: "User", role: User::ROLES[:admin] },
  { email: "procurement@sheffield.ac.uk", forename: "Procurement", surname: "User", role: User::ROLES[:procurement] },
  { email: "requester@sheffield.ac.uk", forename: "Requester", surname: "User", role: User::ROLES[:requester] },
  { email: "restricted@sheffield.ac.uk", forename: "Restricted", surname: "User", role: User::ROLES[:restricted] },
  
]

users_to_create.each do |user_data|
  user = User.find_or_initialize_by(email: user_data[:email])
  user.assign_attributes(
    forename: user_data[:forename],
    surname: user_data[:surname],
    password: seed_password,
    password_confirmation: seed_password,
    role: user_data[:role]
  )
  user.save!
end

#Default test users 
test_users_to_create = [
  { email: "emma.taylor@sheffield.ac.uk", forename: "Emma", surname: "Taylor", role: "Requester" },
  { email: "james.wilson@sheffield.ac.uk", forename: "James", surname: "Wilson", role: "Procurement" },
  { email: "sophie.martin@sheffield.ac.uk", forename: "Sophie", surname: "Martin", role: "Admin" },
  { email: "liam.anderson@sheffield.ac.uk", forename: "Liam", surname: "Anderson", role: "Restricted" },
  { email: "olivia.thomas@sheffield.ac.uk", forename: "Olivia", surname: "Thomas", role: "Requester" },
  { email: "noah.jackson@sheffield.ac.uk", forename: "Noah", surname: "Jackson", role: "Procurement" },
  { email: "isla.white@sheffield.ac.uk", forename: "Isla", surname: "White", role: "Admin" },
  { email: "harry.harris@sheffield.ac.uk", forename: "Harry", surname: "Harris", role: "Restricted" },
  { email: "amelia.clark@sheffield.ac.uk", forename: "Amelia", surname: "Clark", role: "Requester" },
  { email: "jack.lewis@sheffield.ac.uk", forename: "Jack", surname: "Lewis", role: "Procurement" },
  { email: "amojica1@sheffield.ac.uk", forename: "Aaron", surname: "Mojica", role: "Admin" }
]

test_users_to_create.each do |user_data|
  user = User.find_or_initialize_by(email: user_data[:email])
  user.assign_attributes(
    forename: user_data[:forename],
    surname: user_data[:surname],
    password: seed_password,
    password_confirmation: seed_password,
    role: user_data[:role]
  )
  user.save!
end

#Default requests

Request.where(requester_id: 3, title: "Laptop procurement for new starters").first_or_create(
  procurement_team_id: nil, budget_approved: true, budget_value: 5000, cost_code: "CC-001",
  date_required_by: 2.months.from_now, date_submitted: Time.current, department_name: "FCE Faculty of Engineering",
  estimated_procurement_value: 4500, is_renewal: false, key_information: "Dell XPS 15 preferred",
  known_providers: "Dell, Lenovo", requirement_type: "Goods",
  social_value_and_sustainability: "Local supplier preferred", status: "Recieved",
  previous_tier: 1
)

Request.where(requester_id: 5, title: "Design software licences renewal").first_or_create(
  procurement_team_id: 2, budget_approved: false, budget_value: 12000, cost_code: "CC-002",
  date_required_by: 3.months.from_now, date_submitted: 1.week.ago, department_name: "RAO Marketing, Admissions, Recruitment and Communications",
  estimated_procurement_value: 11000, is_renewal: true, key_information: "Adobe Creative Cloud x10 seats",
  known_providers: "Adobe", requirement_type: "Services", status: "TriageStarted",
  social_value_and_sustainability: "Very sustainable", previous_tier: 2
)

Request.where(requester_id: 9, title: "Office furniture for new floor").first_or_create(
  procurement_team_id: 6, budget_approved: true, budget_value: 8000, cost_code: "CC-003",
  date_required_by: 6.weeks.from_now, date_submitted: 3.days.ago, department_name: "HUR Human Resources",
  estimated_procurement_value: 7500, is_renewal: false, key_information: "Standing desks and ergonomic chairs",
  known_providers: "Steelcase, Herman Miller", requirement_type: "GoodsAndServices",
  social_value_and_sustainability: "Sustainably sourced materials required", status: "AwaitingAgreement",
  previous_tier: 3
)

Request.where(requester_id: 3, title: "ERP system consultancy").first_or_create(
  procurement_team_id: 10, budget_approved: true, budget_value: 20000, cost_code: "CC-004",
  date_required_by: 4.months.from_now, date_submitted: 2.weeks.ago, department_name: "FIN Finance",
  estimated_procurement_value: 18000, is_renewal: false, key_information: "SAP implementation support",
  known_providers: "Accenture, Deloitte", requirement_type: "Services",
  social_value_and_sustainability: "Social value report required", status: "AwaitingVendor",
  previous_tier: 1
)

Request.where(requester_id: 5, title: "Cloud hosting renewal").first_or_create(
  procurement_team_id: 6, budget_approved: true, budget_value: 15000, cost_code: "CC-005",
  date_required_by: 2.months.from_now, date_submitted: 4.days.ago, department_name: "CIC IT Services",
  estimated_procurement_value: 14000, is_renewal: true, key_information: "AWS contract renewal",
  known_providers: "AWS, Azure", requirement_type: "Services",
  social_value_and_sustainability: "Very sustainable", status: "CreatingContract", 
  previous_tier: 0
)

Request.where(requester_id: 6, title: "Office furniture for meeting rooms").first_or_create(
  procurement_team_id: nil, budget_approved: true, budget_value: 8000, cost_code: "CC-002",
  date_required_by: 3.months.from_now, date_submitted: Time.current, department_name: "COR Campus Services",
  estimated_procurement_value: 7500, is_renewal: false, key_information: "Ergonomic desks and chairs",
  known_providers: "Herman Miller, Steelcase", requirement_type: "Goods",
  social_value_and_sustainability: "Sustainable materials preferred", status: "Recieved",
  previous_tier: 0
)

#Creating Triages

Triage.where(request_id: 2).first_or_create(
  buy: true,
  buy_not_buy_reason: "Cost effective solution",
  date_started: Time.current,
  date_completed: Time.current + 5.days,
  procurement_route: "FullTender",
  risk_reason: "Budget constraints",
  risk_tier: 1
)

Triage.where(request_id: 3).first_or_create(
  buy: false,
  buy_not_buy_reason: "Supplier unavailable",
  date_started: Time.current.beginning_of_year,
  date_completed: Time.current.beginning_of_year + 3.months + 5.days,
  procurement_route: "DirectAward",
  risk_reason: "Supply chain disruption",
  risk_tier: 2
)

Triage.where(request_id: 4).first_or_create(
  buy: true,
  buy_not_buy_reason: "Strategic partnership",
  date_started: Time.current,
  date_completed: Time.current.beginning_of_year + 6.months + 5.days,
  procurement_route: "FullTender",
  risk_reason: "Market volatility",
  risk_tier: 1
)

Triage.where(request_id: 5).first_or_create(
  buy: false,
  buy_not_buy_reason: "In-house development preferred",
  date_started: Time.current,
  date_completed: Time.current.beginning_of_year + 9.months + 5.days,
  procurement_route: "FullTender",
  risk_reason: "Resource constraints",
  risk_tier: 3
)


#Default Vendors
Vendor.where(id: 1).first_or_create(
  name: "Research CORP",
  category: "ResearchEquipment",
  description: "Master at redoing searches",
  email: "re@search.com",
  phone_number: "+1 123-456-7890",
  address: "1 Research Lane, Science City, SC12345"
)
Vendor.where(id: 2).first_or_create(
  name: "ByteWise IT Solutions",
  category: "IT",
  description: "Comprehensive IT support and infrastructure management",
  email: "support@bytewise.com",
  phone_number: "+1 234-567-8901",
  address: "42 Network Drive, Silicon Valley, CA 94025"
)

Vendor.where(id: 3).first_or_create(
  name: "EstatePro Management",
  category: "Facilities&Estates",
  description: "Full-service facilities and estate management for corporate clients",
  email: "info@estatepro.com",
  phone_number: "+1 345-678-9012",
  address: "100 Grounds Avenue, Property City, TX 75001"
)

Vendor.where(id: 4).first_or_create(
  name: "LabTech Supplies",
  category: "ResearchEquipment",
  description: "Specialist supplier of laboratory and research equipment",
  email: "orders@labtech.com",
  phone_number: "+1 456-789-0123",
  address: "500 Science Park, Lab Town, OH 44101"
)

Vendor.where(id: 5).first_or_create(
  name: "Grand Events Catering",
  category: "CateringEvents",
  description: "Premium catering and event management for corporate functions",
  email: "events@grandevents.com",
  phone_number: "+1 567-890-1234",
  address: "88 Banquet Row, Event City, NY 10001"
)

Vendor.where(id: 6).first_or_create(
  name: "SkillBridge Academy",
  category: "Training&Education",
  description: "Professional development and corporate training programs",
  email: "learn@skillbridge.com",
  phone_number: "+1 678-901-2345",
  address: "7 Learning Lane, Knowledge Town, MA 02101"
)

Vendor.where(id: 7).first_or_create(
  name: "ClearNet Systems",
  category: "IT",
  description: "Cloud networking and cybersecurity solutions for enterprises",
  email: "hello@clearnet.com",
  phone_number: "+1 789-012-3456",
  address: "300 Firewall Blvd, Cyber City, WA 98101"
)

Vendor.where(id: 8).first_or_create(
  name: "BuildSafe Facilities",
  category: "Facilities&Estates",
  description: "Building maintenance, safety inspections and facilities upkeep",
  email: "ops@buildsafe.com",
  phone_number: "+1 890-123-4567",
  address: "9 Maintenance Ave, Repair Town, PA 15201"
)

Vendor.where(id: 9).first_or_create(
  name: "Precision Lab Group",
  category: "ResearchEquipment",
  description: "Advanced scientific instruments and research consumables",
  email: "sales@precisionlab.com",
  phone_number: "+1 901-234-5678",
  address: "21 Instrument Drive, Science City, CA 90001"
)

Vendor.where(id: 10).first_or_create(
  name: "Harvest Table Catering",
  category: "CateringEvents",
  description: "Farm-to-table catering services for conferences and corporate events",
  email: "contact@harvesttable.com",
  phone_number: "+1 012-345-6789",
  address: "55 Orchard Way, Fresh Town, OR 97201"
)

Vendor.where(id: 11).first_or_create(
  name: "EduForward Training",
  category: "Training&Education",
  description: "E-learning platforms and on-site training for workforce development",
  email: "train@eduforward.com",
  phone_number: "+1 111-222-3333",
  address: "18 Campus Road, Edu City, MI 48101"
)

ActiveRecord::Base.connection.reset_pk_sequence!('vendors')
