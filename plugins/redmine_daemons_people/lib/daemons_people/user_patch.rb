# frozen_string_literal: true

module DaemonsPeople
  # Kind is an admin's to set. Redmine leaves a user field that is not "editable" off My account's form, but still
  # takes it from whoever sends it (the API's PUT /my/account.json): without this, a lane could call itself a person.
  # A user being made is not held: the form asks, and whoever makes the user answers.
  module UserPatch
    def daemons_people_kind_is_an_admins
      return if new_record? || User.current.admin?

      field = UserCustomField.find_by(name: DaemonsPeople::KIND_FIELD)
      return unless field

      kept = CustomValue.where(custom_field_id: field.id, customized_type: 'Principal', customized_id: id).pick(:value)
      return if kept.blank? || custom_field_value(field).to_s == kept

      errors.add(:base, l(:error_daemons_people_kind))
    end
  end
end
