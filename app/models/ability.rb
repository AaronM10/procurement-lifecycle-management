# frozen_string_literal: true

class Ability
  include CanCan::Ability

  def initialize(user)
    user ||= User.new(role: User::ROLES[:restricted])

    can :read, :requester_dashboard if user.role_requester?
    can :read, :procurement_dashboard if user.role_procurement?
    can :read, :admin_dashboard if user.role_admin?
    can :read, :reports if user.role_admin? || user.role_procurement?
    can :manage, :user if user.role_admin?

    if user.role_admin? or user.role_procurement?
      can :manage, Request
      can :manage, Vendor
      cannot :create, Request
    else
      can [:new,:read,:create,:index,:show,:search], Request
      cannot [:edit, :destroy,:update], Request
      cannot [:manage], Vendor
    end
    
  end
end
