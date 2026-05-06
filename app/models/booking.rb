class Booking < ApplicationRecord
  belongs_to :flight
  has_many :passengers, dependent: :destroy

  validates :confirmation_code, presence: true, uniqueness: true

  before_validation :generate_confirmation_code, on: :create

  private

  def generate_confirmation_code
    return if confirmation_code.present?

    loop do
      self.confirmation_code = SecureRandom.alphanumeric(6).upcase
      break unless self.class.exists?(confirmation_code: confirmation_code)
    end
  end
end
