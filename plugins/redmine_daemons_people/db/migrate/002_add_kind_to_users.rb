# Kind (T-671): a user is a person or an AI agent, and making one asks which. A user field, so it shows on the form,
# on the user's page and through the API like any other; required, and only an admin sets it.
#
# The users already there are given one so that nothing of theirs stops saving: an account whose login begins
# "lane-" is an AI agent (the lanes the sessions work as), everyone else a person. An admin changes any of them on
# the user's form. Taking the plugin out (VERSION=0) takes the field and its values with it.
class AddKindToUsers < ActiveRecord::Migration[6.1]
  NAME = 'Kind'.freeze
  PERSON = 'Person'.freeze
  AGENT = 'AI agent'.freeze

  def up
    field = UserCustomField.find_or_initialize_by(name: NAME)
    if field.new_record?
      field.field_format = 'list'
      field.possible_values = [PERSON, AGENT]
      field.edit_tag_style = 'check_box' # for one value of a list: radio buttons, both choices on the form
      field.is_required = true
      field.visible = true
      field.editable = false
      field.is_filter = true
      field.description = 'A person, or an AI agent at work.'
      field.save!
      field.update!(position: 1)
    end
    User.where(type: 'User').find_each do |user|
      value = CustomValue.find_or_initialize_by(custom_field_id: field.id, customized_type: 'Principal',
                                                customized_id: user.id)
      next if value.value.present?

      value.value = user.login.to_s.start_with?('lane-') ? AGENT : PERSON
      value.save!
    end
  end

  def down
    UserCustomField.where(name: NAME).destroy_all
  end
end
