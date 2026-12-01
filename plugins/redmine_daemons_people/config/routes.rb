# CodeMusic Daemons: people (T-671)
get 'daemons_people/roster', to: 'daemons_people#roster', as: 'daemons_people_roster'
get 'daemons_people/sprites/:id', to: 'daemons_people#sprite', as: 'daemons_people_sprite', constraints: { id: /\d+/ }
get 'daemons_people/pictures/:user_id', to: 'daemons_people#picture', as: 'daemons_people_picture',
                                        constraints: { user_id: /\d+/ }
post 'daemons_people/pictures/:user_id', to: 'daemons_people#upload', constraints: { user_id: /\d+/ }
delete 'daemons_people/pictures/:user_id', to: 'daemons_people#remove', constraints: { user_id: /\d+/ }
