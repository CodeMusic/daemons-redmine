# frozen_string_literal: true

# CodeMusic Daemons: people (T-671). What a user's picture is: a picture of its own if it has one, else its daemon's
# sprite, else whatever Redmine would draw (its initials).
module DaemonsPeople
  # The user field EUDAIMONIA's dashboard reads and writes (its lanedaemons.ts). Never renamed or rewritten here.
  DAEMON_FIELD = 'Daemon'
  KIND_FIELD = 'Kind'
  PERSON = 'Person'
  AGENT = 'AI agent'
  ROOT = File.expand_path('..', __dir__)
  DATA = File.join(ROOT, 'data')
  FRESH = 5 # seconds a thread may go on using the faces it read, where nothing clears them (a console)

  # What one request has read. Rails clears it between requests and between jobs.
  class Current < ActiveSupport::CurrentAttributes
    attribute :faces
  end

  class << self
    def install
      AvatarsHelper.prepend(AvatarsHelperPatch) unless AvatarsHelper.ancestors.include?(AvatarsHelperPatch)
      unless User.reflect_on_association(:daemons_people_picture)
        # a person who is deleted takes their picture with them
        User.has_one :daemons_people_picture, class_name: 'DaemonsPeoplePicture', dependent: :delete
      end
      unless User.method_defined?(:daemons_people_kind_is_an_admins)
        User.include(UserPatch)
        User.validate :daemons_people_kind_is_an_admins
      end
      Hooks # the view listener registers itself when it is loaded
    end

    def roster
      @roster = Roster.new(DATA) if @roster.nil? || @roster.stale?
      @roster
    end

    # {user id => {of: :own, stamp:} or {of: :daemon, daemon:}} for everyone, read once a request: two small
    # queries however many pictures a page draws.
    def faces
      kept = Current.faces
      now = Process.clock_gettime(Process::CLOCK_MONOTONIC)
      return kept[1] if kept && now - kept[0] < FRESH

      found = read_faces
      Current.faces = [now, found]
      found
    end

    def face_for(user)
      return nil unless user.is_a?(User) && user.id

      faces[user.id]
    end

    def forget_faces
      Current.faces = nil
    end

    private

    def read_faces
      out = {}
      field = UserCustomField.where(name: DAEMON_FIELD).pick(:id)
      if field && roster.any?
        CustomValue.where(custom_field_id: field, customized_type: 'Principal').where.not(value: [nil, ''])
                   .pluck(:customized_id, :value).each do |id, name|
          daemon = roster.by_name(name)
          out[id] = { of: :daemon, daemon: daemon } if daemon
        end
      end
      begin
        DaemonsPeoplePicture.pluck(:user_id, :updated_on).each { |id, at| out[id] = { of: :own, stamp: at.to_i } }
      rescue ActiveRecord::StatementInvalid
        # the plugin's table is not there (before its migration, or once it is taken out): daemons only
      end
      out
    end
  end
end
