class User < ApplicationRecord
  has_many :purchases, dependent: :destroy
  has_many :reviews, dependent: :destroy
  has_many :product_views, dependent: :destroy
  has_one :cart, dependent: :destroy

  validates :name, presence: true
  validates :email, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validate :must_be_adult
  validates :cpf, presence: true, uniqueness: { case_sensitive: false }
  before_validation :normalize_name
  PHONE_REGEX = /\A(?:\(?\d{2}\)?\s?)?9\d{4}-?\d{4}\z/

  validates :phone, presence: true,
                    uniqueness: { case_sensitive: false },
                    format: { with: PHONE_REGEX, message: "deve ser um telemóvel válido com DDD (ex: 11999999999)" }
  before_validation :normalize_phone
 
  enum :state, {
    AC: 0, AL: 1, AP: 2, AM: 3, BA: 4, CE: 5, DF: 6, ES: 7, GO: 8, MA: 9,
    MT: 10, MS: 11, MG: 12, PA: 13, PB: 14, PR: 15, PE: 16, PI: 17, RJ: 18,
    RN: 19, RS: 20, RO: 21, RR: 22, SC: 23, SP: 24, SE: 25, TO: 26
  }

  def must_be_adult
    return if birth_date.blank?

    if birth_date > 18.years.ago.to_date
      errors.add(:birth_date, "must be at least 18 years old")
    end
  end

  def normalize_name
    return if name.blank?

    self.name = name.split.map(&:capitalize).join(" ")
  end

  def to_param
    cpf
  end



  private

  def normalize_phone
    self.phone = phone.gsub(/\D/, '') if phone.present?
  end
end
