# frozen_string_literal: true

module DaemonsPeople
  class Hooks < Redmine::Hook::ViewListener
    # the admin's form for a user, and a user's own My account
    render_on :view_users_form, partial: 'daemons_people/picker'
    render_on :view_my_account, partial: 'daemons_people/picker'

    # every page draws pictures, so every page has their few lines of style
    def view_layouts_base_html_head(_context = {})
      stylesheet_link_tag('daemons_people', plugin: 'redmine_daemons_people')
    end
  end
end
