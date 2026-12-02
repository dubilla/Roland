require "rails_helper"

RSpec.describe Tournament, type: :model do
  let!(:tournament) { create :tournament }
  describe '#slot_depth' do
    context "with no depth" do
      let!(:first_round_slot1) { create :slot, tournament: tournament }
      let!(:first_round_slot2) { create :slot, tournament: tournament }
      it 'returns the depth of ancestry of the slots in the tournament' do
        expect(tournament.slot_depth).to eq 0
      end
    end
    context "with three layers of slots" do
      let!(:first_round_slot) { create :slot, tournament: tournament, parent: second_round_slot }
      let!(:second_round_slot) { create :slot, tournament: tournament, parent: third_round_slot }
      let!(:third_round_slot) { create :slot, tournament: tournament }
      it 'returns the depth of ancestry of the slots in the tournament' do
        expect(tournament.slot_depth).to eq 2
      end
    end
  end

  describe "#locked?" do
    it "requires a start time" do
      expect(build(:tournament, starts_at: nil)).not_to be_valid
    end

    it "is unlocked before the start time" do
      expect(build(:tournament, starts_at: 1.minute.from_now)).not_to be_locked
    end

    it "locks at the start time" do
      expect(build(:tournament, starts_at: Time.current)).to be_locked
    end

    it "can be locked by hand before the start time" do
      expect(build(:tournament, starts_at: 1.day.from_now, locked: true)).to be_locked
    end
  end

  describe ".unstarted" do
    it "includes only tournaments that have not started" do
      create :tournament, starts_at: 1.minute.ago

      expect(Tournament.unstarted).to contain_exactly(tournament)
    end
  end
end
