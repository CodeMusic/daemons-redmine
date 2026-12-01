post 'issues/:id/tiiny/flesh', to: 'tiiny#flesh', as: 'tiiny_flesh'
post 'issues/:id/tiiny/accept', to: 'tiiny#accept', as: 'tiiny_accept'
match 'projects/:project_id/tiiny', to: 'tiiny#ask', as: 'tiiny_ask', via: [:get, :post]
get 'tiiny/jobs/:job', to: 'tiiny#job', as: 'tiiny_job'
