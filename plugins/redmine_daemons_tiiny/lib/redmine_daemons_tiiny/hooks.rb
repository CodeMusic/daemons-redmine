module RedmineDaemonsTiiny
  # the Tiiny's panel under a ticket's description, for whoever may ask it in that project
  class Hooks < Redmine::Hook::ViewListener
    render_on :view_issues_show_description_bottom, partial: 'tiiny/issue_panel'
  end
end
