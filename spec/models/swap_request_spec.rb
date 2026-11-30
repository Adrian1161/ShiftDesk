require "rails_helper"

RSpec.describe SwapRequest, type: :model do
  let(:business) { Business.create!(name: "Corner Cafe") }
  let(:week) { business.schedule_weeks.create!(week_start: Date.new(2026, 11, 2), status: :published) }

  def member(name, business: self.business)
    user = User.create!(name: name, email: "#{name.parameterize}@example.com",
                        password: "secret123", password_confirmation: "secret123")
    Membership.create!(user: user, business: business, role: "employee")
  end

  def shift_for(membership, day: "2026-11-05", week: self.week)
    week.shifts.create!(membership: membership,
                        starts_at: Time.zone.parse("#{day} 09:00"), ends_at: Time.zone.parse("#{day} 17:00"))
  end

  let(:sam) { member("Sam Employee") }
  let(:casey) { member("Casey Coworker") }
  let(:shift) { shift_for(sam) }

  # "Now" is Wednesday, Nov 4, 2026 at noon.
  around { |example| travel_to(Time.zone.local(2026, 11, 4, 12)) { example.run } }

  describe "offering a shift" do
    it "starts as an offer with no taker" do
      swap_request = SwapRequest.create!(shift: shift, requester: sam)

      expect(swap_request).to be_offered
      expect(swap_request.taker).to be_nil
    end

    it "only allows offering your own shift" do
      swap_request = SwapRequest.new(shift: shift, requester: casey)

      expect(swap_request).not_to be_valid
      expect(swap_request.errors[:shift]).to include("must be one of your own shifts")
    end

    it "does not allow offering an unassigned shift" do
      unassigned = week.shifts.create!(starts_at: Time.zone.parse("2026-11-06 09:00"),
                                       ends_at: Time.zone.parse("2026-11-06 17:00"))

      expect(SwapRequest.new(shift: unassigned, requester: sam)).not_to be_valid
    end

    it "requires the shift to be in a published schedule" do
      draft_week = business.schedule_weeks.create!(week_start: Date.new(2026, 11, 9))
      swap_request = SwapRequest.new(shift: shift_for(sam, day: "2026-11-10", week: draft_week), requester: sam)

      expect(swap_request).not_to be_valid
      expect(swap_request.errors[:shift]).to include("must be in a published schedule")
    end

    it "does not allow offering a shift that has already started" do
      started = shift_for(sam, day: "2026-11-04")

      swap_request = SwapRequest.new(shift: started, requester: sam)

      expect(swap_request).not_to be_valid
      expect(swap_request.errors[:shift]).to include("has already started")
    end

    it "allows only one swap in progress per shift" do
      SwapRequest.create!(shift: shift, requester: sam)

      duplicate = SwapRequest.new(shift: shift, requester: sam)

      expect(duplicate).not_to be_valid
      expect(duplicate.errors[:shift]).to include("is already offered to your coworkers")
    end

    it "allows offering the shift again after an earlier swap was rejected" do
      SwapRequest.create!(shift: shift, requester: sam).rejected!

      expect(SwapRequest.new(shift: shift, requester: sam)).to be_valid
    end
  end

  describe "#accept_by" do
    let(:swap_request) { SwapRequest.create!(shift: shift, requester: sam) }

    it "lets a coworker accept, pending manager approval, without reassigning the shift" do
      expect(swap_request.accept_by(casey)).to be(true)

      expect(swap_request.reload).to be_accepted
      expect(swap_request.taker).to eq(casey)
      expect(shift.reload.membership).to eq(sam)
    end

    it "does not let the requester accept their own shift" do
      expect(swap_request.accept_by(sam)).to be(false)
      expect(swap_request.errors[:base]).to include("You cannot accept your own shift.")
      expect(swap_request.reload).to be_offered
    end

    it "does not let someone from another business accept" do
      outsider = member("Olly Outsider", business: Business.create!(name: "Other Cafe"))

      expect(swap_request.accept_by(outsider)).to be(false)
      expect(swap_request.errors[:base]).to include("You can only accept shifts at your own business.")
    end

    it "does not let a second coworker accept once it is taken" do
      swap_request.accept_by(casey)

      expect(swap_request.accept_by(member("Riley Coworker"))).to be(false)
      expect(swap_request.errors[:base]).to include("This shift is no longer up for grabs.")
      expect(swap_request.reload.taker).to eq(casey)
    end

    it "does not allow accepting a shift that has already started" do
      swap_request
      # The offer was made earlier; by now the shift is under way.
      shift.update_columns(starts_at: 1.hour.ago)

      expect(swap_request.reload.accept_by(casey)).to be(false)
      expect(swap_request.errors[:base]).to include("This shift has already started.")
    end
  end

  describe ".for_business" do
    it "returns only swaps for shifts at that business" do
      swap_request = SwapRequest.create!(shift: shift, requester: sam)
      other_business = Business.create!(name: "Other Cafe")
      other_week = other_business.schedule_weeks.create!(week_start: Date.new(2026, 11, 2), status: :published)
      other_member = member("Olly Outsider", business: other_business)
      SwapRequest.create!(shift: shift_for(other_member, week: other_week), requester: other_member)

      expect(SwapRequest.for_business(business)).to eq([ swap_request ])
    end
  end
end
