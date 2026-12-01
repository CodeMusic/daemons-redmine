require 'net/http'
require 'json'

module RedmineDaemonsTiiny
  # EUDAIMONIA's /api/tiiny/*, asked as the reader: their own Redmine key proves who asks (EUDAIMONIA asks Redmine).
  module Eudaimonia
    class Failed < StandardError; end
    TICKET = /\A[TCEB]-\d{1,5}\z/

    def self.url
      (Setting.plugin_redmine_daemons_tiiny['eudaimonia_url'].presence || 'http://host.docker.internal:4741').chomp('/')
    end

    # an asking answers at once with a job ({job: id}); the page comes back for it with `get`
    def self.post(path, body, user)
      call(Net::HTTP::Post, path, user) { |req| req.body = body.to_json }
    end

    def self.get(path, user)
      call(Net::HTTP::Get, path, user)
    end

    def self.call(kind, path, user)
      uri = URI("#{url}/api/tiiny/#{path}")
      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl = uri.scheme == 'https'
      http.open_timeout = 5
      http.read_timeout = 30
      req = kind.new(uri, 'Content-Type' => 'application/json', 'X-Redmine-Key' => user.api_key)
      yield req if block_given?
      res = http.request(req)
      v = JSON.parse(res.body) rescue {}
      raise Failed, (v['error'] || "EUDAIMONIA answered #{res.code}") unless res.is_a?(Net::HTTPSuccess)
      v
    rescue Failed
      raise
    rescue StandardError => e
      raise Failed, "EUDAIMONIA could not be reached at #{url} (#{e.class.name.demodulize})"
    end

    # the ticket's id (T-661) when it carries one, else its own words
    def self.ticket_or_words(issue)
      id = issue.custom_field_values.find { |v| v.custom_field.name == 'Ticket' }&.value.to_s.strip
      return { ticket: id } if TICKET.match?(id)
      notes = issue.journals.where.not(notes: [nil, '']).reorder(created_on: :desc).limit(5).map(&:notes).reverse
      { item: { title: issue.subject, description: issue.description.to_s, notes: notes } }
    end

    # T-661 -> its Redmine issue, for links in an answer
    def self.issues_for(ids)
      field = IssueCustomField.find_by(name: 'Ticket')
      return {} unless field && ids.any?
      CustomValue.where(custom_field_id: field.id, customized_type: 'Issue', value: ids).pluck(:value, :customized_id).to_h
    end
  end
end
