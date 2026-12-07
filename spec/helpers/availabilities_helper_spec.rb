require "rails_helper"

RSpec.describe AvailabilitiesHelper, type: :helper do
  describe "#availability_day_options" do
    it "lists the days Monday first, with Date#wday numbers as values" do
      options = helper.availability_day_options

      expect(options.first).to eq([ "Monday", 1 ])
      expect(options.last).to eq([ "Sunday", 0 ])
      expect(options.size).to eq(7)
    end
  end

  describe "#availability_window" do
    it "describes a window in words" do
      window = Availability.new(day_of_week: 3, start_time: "08:30", end_time: "16:00")

      expect(helper.availability_window(window)).to eq("Wednesday 8:30 AM to 4:00 PM")
    end
  end
end
