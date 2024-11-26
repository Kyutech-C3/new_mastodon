# frozen_string_literal: true

class RequestCustomEmoji < ApplicationRecord
  include Attachmentable

  belongs_to :account

  enum :state, { pending: 0, approved: 1, rejected: 2 }

  has_attached_file :image, styles: { static: { format: 'png', convert_options: '-coalesce +profile "!icc,*" +set date:modify +set date:create +set date:timestamp', file_geometry_parser: FastGeometryParser } }, validate_media_type: false, processors: [:lazy_thumbnail]

  validates_attachment :image, content_type: { content_type: CustomEmoji::IMAGE_MIME_TYPES }, presence: true, size: { less_than: CustomEmoji::LIMIT }
  validates :shortcode, format: { with: CustomEmoji::SHORTCODE_ONLY_RE }, length: { minimum: CustomEmoji::MINIMUM_SHORTCODE_SIZE, maximum: CustomEmoji::MAX_SHORTCODE_SIZE }
  # The existing request table has no unique index.
  validates :shortcode, uniqueness: true # rubocop:disable Rails/UniqueValidationWithoutIndex
  validate :shortcode_available, on: :create

  def to_log_human_identifier
    shortcode
  end

  private

  def shortcode_available
    return unless CustomEmoji.local.exists?(shortcode: shortcode)

    errors.add(:shortcode, I18n.t('settings.request_custom_emojis.errors.already_exists'))
  end
end
