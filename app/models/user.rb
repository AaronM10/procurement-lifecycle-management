# == Schema Information
#
# Table name: users
#
#  account_type        :string
#  id                  :bigint           not null, primary key
#  current_sign_in_at  :datetime
#  current_sign_in_ip  :string
#  email               :string           default(""), not null
#  encrypted_password  :string           default(""), not null
#  forename            :string
#  givenname           :string
#  last_sign_in_at     :datetime
#  last_sign_in_ip     :string
#  mail                :string
#  ou                  :string
#  remember_created_at :datetime
#  role                :enum             default("requester"), not null
#  sign_in_count       :integer          default(0), not null
#  sn                  :string
#  surname             :string
#  uid                 :string
#  username            :string
#
# Indexes
#
#  index_users_on_lower_email  (lower((email)::text)) UNIQUE WHERE ((email)::text <> ''::text)
#  index_users_on_uid          (uid) UNIQUE WHERE (((uid)::text IS NOT NULL) AND ((uid)::text <> ''::text))
#  index_users_on_username     (username) UNIQUE WHERE (((username)::text IS NOT NULL) AND ((username)::text <> ''::text))
#
class User < ApplicationRecord
  include EpiCas::DeviseHelper

  devise :database_authenticatable,
         :cas_authenticatable,
         :rememberable,
         :validatable,
         :trackable

  ROLES = {
    admin: "Admin",
    procurement: "Procurement",
    requester: "Requester",
    restricted: "Restricted"
  }.freeze
  SHEFFIELD_EMAIL_DOMAIN = "sheffield.ac.uk"

  ADMIN_EMAILS = %w[
    r.farrow@sheffield.ac.uk
    m.hardy@sheffield.ac.uk
    james.noble@sheffield.ac.uk
    j.a.platts@sheffield.ac.uk
    c.scholey@sheffield.ac.uk
    jamie.shaw@sheffield.ac.uk
    philip.c.smith@sheffield.ac.uk
    r.kelsall@sheffield.ac.uk
    s.trezise@sheffield.ac.uk
    mvovides1@sheffield.ac.uk
  ].freeze

  PROCUREMENT_EMAILS = %w[
    r.e.hirst@sheffield.ac.uk
    c.a.kelly@sheffield.ac.uk
    l.w.marsden@sheffield.ac.uk
    lindsey.marsh@sheffield.ac.uk
    dave.middle@sheffield.ac.uk
    g.mujtaba@sheffield.ac.uk
    l.norburn@sheffield.ac.uk
    james.rainbow@sheffield.ac.uk
    samantha.walker@sheffield.ac.uk
    yi.wu@sheffield.ac.uk
    m.andrews@sheffield.ac.uk
    n.aquino@sheffield.ac.uk
    d.buttle@sheffield.ac.uk
    r.chesterton@sheffield.ac.uk
    l.dhlamini@sheffield.ac.uk
    s.e.fenn@sheffield.ac.uk
    l.j.hill@sheffield.ac.uk
    r.m.hill@sheffield.ac.uk
    claire.keighley@sheffield.ac.uk
    k.kelly@sheffield.ac.uk
    d.l.smith@sheffield.ac.uk
    a.wee@sheffield.ac.uk
    h.whyatt@sheffield.ac.uk
  ].freeze

  enum :role, ROLES, prefix: true

  #Links requester and procurement team member to request
  has_many :requester_requests, foreign_key: "requester_id"
  has_many :procurement_requests, foreign_key: "procurement_team_id"

  before_validation :normalize_identity_fields
  before_create :assign_role_by_email

  validates :email, presence: true,
                    uniqueness: { case_sensitive: false }
  validate :email_must_be_from_sheffield

  def generate_attributes_from_ldap_info
    ldap_uid = ldap_attribute_value(uid)
    ldap_givenname = ldap_attribute_value(givenname)
    ldap_surname = ldap_attribute_value(sn)
    ldap_mail = ldap_attribute_value(mail)

    self.uid = ldap_uid if ldap_uid.present?
    self.givenname = ldap_givenname if ldap_givenname.present?
    self.sn = ldap_surname if ldap_surname.present?
    self.mail = ldap_mail.downcase if ldap_mail.present?
    self.username = ldap_uid.presence || username
    self.forename = ldap_givenname.presence || forename
    self.surname = ldap_surname.presence || surname
    self.email = ldap_mail.downcase if ldap_mail.present?
  end

  def password_required?
    return false if username.present? && password.blank? && password_confirmation.blank?

    super
  end

  private

    def assign_role_by_email
      if ADMIN_EMAILS.include?(email)
        self.role = :admin
      elsif PROCUREMENT_EMAILS.include?(email)
        self.role = :procurement
      end
    end

    def ldap_attribute_value(value)
      return value.first if value.is_a?(Array)
      return JSON.parse(value).first if value.is_a?(String) && value.start_with?("[")

      value
    rescue JSON::ParserError
      value
    end

    def normalize_identity_fields
      self.username = username.to_s.strip.downcase if username.present?
      self.email = email.to_s.strip.downcase
    end

    def email_must_be_from_sheffield
      return if email.blank?
      return if /\A[^@\s]+@#{Regexp.escape(SHEFFIELD_EMAIL_DOMAIN)}\z/.match?(email)

      errors.add(:email, "must use a University of Sheffield email address")
    end

end
