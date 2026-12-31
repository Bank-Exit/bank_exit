require 'csv'

# Downloads the rows of an export, in CSV and in JSON. Both formats hold
# the same flat rows: the CSV headers are the given ones, the JSON keys
# are the keys of each row.
module Exportable
  extend ActiveSupport::Concern

  private

  # @param rows [Array<Hash>] the exported rows, with scalar values
  # @param headers [Array<Symbol>] the columns of the CSV, even without rows
  # @param filename [String] the base name of the downloaded file
  def respond_to_export(rows, headers:, filename:)
    respond_to do |format|
      format.csv do
        send_data rows_to_csv(rows, headers),
                  filename: "#{filename}.csv",
                  type: 'text/csv; charset=utf-8'
      end

      format.json do
        send_data rows.to_json,
                  filename: "#{filename}.json",
                  type: 'application/json; charset=utf-8'
      end
    end
  end

  def rows_to_csv(rows, headers)
    CSV.generate(headers: true) do |csv|
      csv << headers

      rows.each do |row|
        csv << headers.map { |header| row[header] }
      end
    end
  end
end
