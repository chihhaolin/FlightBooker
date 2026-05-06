class BookingsController < ApplicationController
  PASSENGER_LIMIT = 4

  def new
    @flight = Flight.find(params[:flight_id])
    @num_tickets = (params[:num_tickets].presence || 1).to_i.clamp(1, PASSENGER_LIMIT)
    @booking = Booking.new(flight: @flight)
    @num_tickets.times { @booking.passengers.build }
  end

  def create
    @booking = Booking.new(booking_params)
    if @booking.save
      redirect_to @booking, notice: "Booking confirmed."
    else
      @flight = @booking.flight
      @num_tickets = @booking.passengers.size
      render :new, status: :unprocessable_entity
    end
  end

  def show
    @booking = Booking.find_by!(confirmation_code: params[:id])
  end

  private

  def booking_params
    params.require(:booking).permit(:flight_id, passengers_attributes: [ :name, :email ])
  end
end
