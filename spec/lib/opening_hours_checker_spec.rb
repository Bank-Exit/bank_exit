require 'rails_helper'

RSpec.describe OpeningHoursChecker do
  describe '.open_rule_index' do
    # 2026-12-07 is a monday.
    [
      ['Mo-Fr 10:00-12:00,14:00-18:00', '2026-12-07 09:59', nil],
      ['Mo-Fr 10:00-12:00,14:00-18:00', '2026-12-07 10:00', 0],
      ['Mo-Fr 10:00-12:00,14:00-18:00', '2026-12-07 12:00', nil],
      ['Mo-Fr 10:00-12:00,14:00-18:00', '2026-12-11 17:59', 0],
      ['Mo-Fr 10:00-12:00,14:00-18:00', '2026-12-12 11:00', nil],
      # Single days
      ['Mo,We 10:00-18:00', '2026-12-08 11:00', nil],
      ['Mo,We 10:00-18:00', '2026-12-09 11:00', 0],
      # Days over two weeks
      ['Sa-Mo 10:00-18:00', '2026-12-07 11:00', 0],
      ['Sa-Mo 10:00-18:00', '2026-12-13 11:00', 0],
      ['Sa-Mo 10:00-18:00', '2026-12-08 11:00', nil],
      # Hours after midnight
      ['Fr 22:00-02:00', '2026-12-11 23:00', 0],
      ['Fr 22:00-02:00', '2026-12-12 01:59', 0],
      ['Fr 22:00-02:00', '2026-12-12 02:00', nil],
      ['Fr 22:00-02:00', '2026-12-11 01:00', nil],
      ['Su 22:00-26:00', '2026-12-07 01:00', 0],
      ['Mo 10:00-24:00', '2026-12-07 23:59', 0],
      ['Mo 10:00-24:00', '2026-12-08 00:00', nil],
      # Several rules
      ['Mo-Fr 10:00-18:00; Sa 10:00-12:00', '2026-12-11 11:00', 0],
      ['Mo-Fr 10:00-18:00; Sa 10:00-12:00', '2026-12-12 11:00', 1],
      ['Fr 22:00-02:00; Sa 10:00-12:00', '2026-12-12 01:00', 0],
      # Overridden days
      ['Mo-Su 09:00-18:00; We 10:00-12:00', '2026-12-09 11:00', 1],
      ['Mo-Su 09:00-18:00; We off', '2026-12-09 11:00', nil],
      ['Mo-Su 09:00-18:00; We off', '2026-12-10 11:00', 0],
      # Always open
      ['24/7', '2026-12-13 03:00', 0],
      # Unsupported rules on other days
      ['Mo-Fr 09:00-19:00; Sa "by appointment"', '2026-12-07 11:00', 0],
      ['Mo-Fr 09:00-19:00; Sa "by appointment"', '2026-12-12 11:00', nil],
      ['Mo-Fr 09:00-19:00; Sa,Su 10:00+', '2026-12-07 11:00', 0],
      ['Mo-Fr 09:00-19:00; Fr "by appointment"', '2026-12-11 11:00', nil],
      # Additional rules
      ['We 09:00-19:00; Mo 10:00-12:00, We 14:00-18:00', '2026-12-09 11:00', 0],
      # Unsupported or missing values
      ['"by appointment"', '2026-12-07 11:00', nil],
      ['Mo-Fr 10:00+', '2026-12-07 11:00', nil],
      ['Mo-Fr 10:00-18:00; Dec off', '2026-12-07 11:00', nil],
      ['', '2026-12-07 11:00', nil],
      [nil, '2026-12-07 11:00', nil]
    ].each do |opening_hours, time, expected|
      it "returns #{expected.inspect} for #{opening_hours.inspect} on #{time}" do
        expect(described_class.open_rule_index(opening_hours, Time.zone.parse(time))).to eq expected
      end
    end
  end
end
