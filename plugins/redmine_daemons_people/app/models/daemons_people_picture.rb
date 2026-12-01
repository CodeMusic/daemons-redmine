# frozen_string_literal: true

# A user's own picture, in place of its daemon: one a user, already made small and clean (DaemonsPeople::ImageClean).
# It is kept in the database, so the nightly dump carries it and nothing of it is a file anyone can browse to.
class DaemonsPeoplePicture < ApplicationRecord
  belongs_to :user

  validates :user_id, presence: true, uniqueness: true
  validates :content_type, inclusion: { in: %w[image/png image/jpeg] }
  validates :data, presence: true
end
