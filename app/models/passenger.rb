class Passenger < ApplicationRecord
  belongs_to :booking

  validates :name, :email, presence: true

  after_create_commit :send_confirmation_email

  private

  def send_confirmation_email
    PassengerMailer.confirmation_email(self).deliver_later
  end
end
