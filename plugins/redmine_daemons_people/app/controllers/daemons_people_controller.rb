# frozen_string_literal: true

# CodeMusic Daemons: people (T-671). The daemons a picture is picked from, their sprites, and a user's own picture:
# shown, kept and given back.
class DaemonsPeopleController < ApplicationController
  MAX_BYTES = 300 * 1024 # the browser sends about 30 KB (256 by 256); this is the most that is ever read

  before_action :find_person, only: [:picture, :upload, :remove]
  before_action :may_change, only: [:upload, :remove]
  accept_api_auth :roster, :picture # reading, with a key as well as a session; changing a picture takes a session

  # GET /daemons_people/roster -- the daemons, grouped by type, for the picker
  def roster
    groups = DaemonsPeople.roster.groups.map do |g|
      { type: g[:type], colour: g[:colour],
        daemons: g[:daemons].map do |d|
          { id: d.id, number: d.number, name: d.name, sprite: daemons_people_sprite_path(d.id, format: 'png') }
        end }
    end
    expires_in 10.minutes
    render json: { groups: groups }
  end

  # GET /daemons_people/sprites/<id>.png -- a daemon's front sprite, by its INDEX card's number
  def sprite
    daemon = DaemonsPeople.roster.by_id(params[:id])
    file = daemon && DaemonsPeople.roster.sprite_file(daemon)
    return render_404 unless file

    expires_in 1.day, public: true
    send_file file, type: 'image/png', disposition: 'inline'
  end

  # GET /daemons_people/pictures/<user id> -- a user's own picture, for whoever Redmine lets see that person: a
  # picture of a person is not the site's to hand to a stranger, so with no project public nobody signed out is
  # sent one. A daemon's sprite (above) is anyone's.
  def picture
    kept = @person.visible? ? DaemonsPeoplePicture.find_by(user_id: @person.id) : nil
    return render_404 unless kept

    response.headers['X-Content-Type-Options'] = 'nosniff'
    expires_in 30.days # its address carries ?v=<when it was kept>, so a new picture is a new address
    send_data kept.data, type: kept.content_type, disposition: 'inline'
  end

  # POST /daemons_people/pictures/<user id>, the file as "picture"
  def upload
    sent = params[:picture]
    raw = sent.respond_to?(:read) ? sent.read(MAX_BYTES + 1) : nil
    return refuse(:error_daemons_people_none) if raw.blank?
    return refuse(:error_daemons_people_size) if raw.bytesize > MAX_BYTES

    clean = DaemonsPeople::ImageClean.clean(raw)
    return refuse(:error_daemons_people_type) unless clean

    kept = DaemonsPeoplePicture.find_or_initialize_by(user_id: @person.id)
    # a picture's address carries the second it was kept, so a new picture is always at least a second newer
    at = [Time.current, kept.updated_on ? kept.updated_on + 1 : nil].compact.max
    kept.assign_attributes(content_type: clean.type, data: clean.bytes, updated_on: at)
    kept.save!
    DaemonsPeople.forget_faces
    render json: { ok: true, src: daemons_people_picture_path(@person.id, v: kept.updated_on.to_i),
                   notice: l(:notice_daemons_people_kept) }
  end

  # DELETE /daemons_people/pictures/<user id> -- back to the daemon
  def remove
    DaemonsPeoplePicture.where(user_id: @person.id).delete_all
    DaemonsPeople.forget_faces
    render json: { ok: true, notice: l(:notice_daemons_people_removed) }
  end

  private

  def find_person
    @person = User.where(type: 'User').find_by(id: params[:user_id])
    render_404 unless @person
  end

  # a picture is changed by the person it is of, or by an admin
  def may_change
    return true if User.current.logged? && (User.current.admin? || User.current == @person)

    deny_access
    false
  end

  def refuse(key)
    render json: { ok: false, error: l(key) }, status: :unprocessable_entity
  end
end
