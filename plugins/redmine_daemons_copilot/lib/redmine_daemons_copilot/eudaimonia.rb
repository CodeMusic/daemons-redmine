require 'net/http'
require 'json'

module RedmineDaemonsCopilot
  # EUDAIMONIA's /api/copilot/*, asked as the reader: their own Redmine key proves who asks (EUDAIMONIA asks Redmine).
  module Eudaimonia
    # a refusal, with the status EUDAIMONIA gave it (502 when it could not be reached at all)
    class Failed < StandardError
      attr_reader :status
      def initialize(message, status = 502)
        super(message)
        @status = status
      end
    end
    TICKET = /\A[TCEB]-\d{1,5}\z/

    def self.url
      (Setting.plugin_redmine_daemons_copilot['eudaimonia_url'].presence || 'http://host.docker.internal:4741').chomp('/')
    end

    def self.call(kind, path, user, body = nil, timeout = 30)
      uri = URI("#{url}/api/copilot/#{path}")
      http = Net::HTTP.new(uri.host, uri.port)
      http.use_ssl = uri.scheme == 'https'
      http.open_timeout = 5
      http.read_timeout = timeout
      req = kind.new(uri, 'Content-Type' => 'application/json', 'X-Redmine-Key' => user.api_key)
      req.body = body.to_json if body
      res = http.request(req)
      v = JSON.parse(res.body) rescue {}
      unless res.is_a?(Net::HTTPSuccess)
        code = res.code.to_i
        raise Failed.new(v['error'] || "EUDAIMONIA answered #{res.code}", [400, 403, 404].include?(code) ? code : 502)
      end
      v
    rescue Failed
      raise
    rescue StandardError => e
      raise Failed.new("EUDAIMONIA could not be reached at #{url} (#{e.class.name.demodulize})")
    end

    # what a page is about: a ticket of ours by its id, any other ticket by its own words, else the project
    def self.context(project, issue)
      if issue
        id = issue.custom_field_values.find { |v| v.custom_field.name == 'Ticket' }&.value.to_s.strip
        return { kind: 'ticket', id: id } if TICKET.match?(id)
        return { kind: 'issue', id: issue.id.to_s, title: "##{issue.id} #{issue.subject}", text: issue.description.to_s[0, 4000] }
      end
      { kind: 'project', id: project.identifier, title: project.name, text: project.description.to_s[0, 2000] }
    end

    # the team's daemons: each active user's Daemon field, with its INDEX number and sprite where the roster knows it
    def self.team
      field = UserCustomField.find_by(name: 'Daemon')
      return [] unless field
      roster = defined?(DaemonsPeople) && DaemonsPeople.respond_to?(:roster) ? DaemonsPeople.roster : nil
      User.active.where(type: 'User').sort_by(&:name).filter_map do |u|
        name = u.custom_field_value(field).to_s.strip
        d = roster&.by_name(name)
        next unless name.present? && d
        { id: d.id, name: d.name, user: u.name }
      end
    end
  end
end
