# frozen_string_literal: true

module DaemonsPeople
  # The daemons a picture can be picked from: data/daemons.json and data/sprites/<id>.png, made on the server by
  # build.sh from the companion's INDEX cards and DAEMONS' own sprites. None of it is in this repository. A daemon's id
  # is its INDEX card's, the same number EUDAIMONIA's /sprite/<id>.png uses.
  class Roster
    Daemon = Struct.new(:id, :number, :name, :types)

    def initialize(dir)
      @dir = dir
      @file = File.join(dir, 'daemons.json')
      @mtime = mtime
      data = @mtime ? JSON.parse(File.read(@file)) : {}
      @types = Array(data['types']).map { |t| { name: t['name'].to_s, colour: t['colour'].to_s } }
      @daemons = Array(data['daemons']).map do |d|
        Daemon.new(d['id'].to_i, d['number'].to_s, d['name'].to_s, Array(d['types']).map(&:to_s))
      end
      @by_id = {}
      @by_name = {}
      @daemons.each do |d|
        @by_id[d.id] = d
        @by_name[d.name.upcase] ||= d
      end
    rescue JSON::ParserError
      @types = []
      @daemons = []
      @by_id = {}
      @by_name = {}
    end

    def stale?
      mtime != @mtime
    end

    def any?
      @daemons.any?
    end

    def by_id(id)
      @by_id[id.to_i]
    end

    def by_name(name)
      @by_name[name.to_s.strip.upcase]
    end

    def sprite_file(daemon)
      file = File.join(@dir, 'sprites', "#{daemon.id}.png")
      File.file?(file) ? file : nil
    end

    # Grouped by a daemon's first type, in the chart's order, as EUDAIMONIA's picker groups them.
    def groups
      @groups ||= @types.filter_map do |t|
        of_type = @daemons.select { |d| d.types.first == t[:name] }
        { type: t[:name], colour: t[:colour], daemons: of_type } if of_type.any?
      end
    end

    private

    def mtime
      File.exist?(@file) ? File.mtime(@file) : nil
    end
  end
end
