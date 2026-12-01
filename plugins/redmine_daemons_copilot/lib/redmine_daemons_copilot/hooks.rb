module RedmineDaemonsCopilot
  # the pane, on every page of a project where its reader may talk with daemons
  class Hooks < Redmine::Hook::ViewListener
    render_on :view_layouts_base_body_bottom, partial: 'copilot/pane'
  end
end
