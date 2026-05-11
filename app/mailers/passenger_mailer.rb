class PassengerMailer < ApplicationMailer
  helper :flights

  def confirmation_email(passenger)
    @passenger = passenger
    @booking   = passenger.booking
    @flight    = @booking.flight

    mail(
      to: @passenger.email,
      subject: "Your flight booking is confirmed (##{@booking.confirmation_code})"
    )
  end
end
