# frozen_string_literal: true

module DaemonsPeople
  # Laid over Redmine's AvatarsHelper#avatar: wherever Redmine draws a user's picture, a user who has a picture of
  # their own or a daemon is drawn with it. Anyone else (no daemon, the anonymous user, a group) is Redmine's to draw.
  module AvatarsHelperPatch
    def avatar(user, options = {})
      # no routes here (a mail, a script): Redmine's own picture
      face = respond_to?(:daemons_people_picture_path) ? DaemonsPeople.face_for(user) : nil
      return super unless face

      size = (options[:size] || GravatarHelper::DEFAULT_OPTIONS[:size]).to_i
      src =
        if face[:of] == :own
          daemons_people_picture_path(user.id, v: face[:stamp])
        else
          daemons_people_sprite_path(face[:daemon].id, format: 'png')
        end
      css = ['avatar', 'gravatar', 'daemons-face', "daemons-face-#{face[:of]}", options[:class]].compact.join(' ')
      tag.img(src: src, alt: '', title: options[:title] || user.name, class: css, width: size, height: size,
              loading: 'lazy')
    end
  end
end
