post 'projects/:project_id/copilot/say', to: 'copilot#say', as: 'copilot_say'
get 'projects/:project_id/copilot/talks', to: 'copilot#talks', as: 'copilot_talks'
get 'projects/:project_id/copilot/talks/:talk', to: 'copilot#talk', as: 'copilot_talk', constraints: { talk: /[0-9A-Za-z_-]{6,64}/ }
