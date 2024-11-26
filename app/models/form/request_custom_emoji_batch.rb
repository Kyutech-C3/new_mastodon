# frozen_string_literal: true

class Form::RequestCustomEmojiBatch < Form::BaseBatch
  attr_accessor :request_custom_emoji_ids

  def save
    return no_requests_selected if request_custom_emojis.empty?

    case action
    when 'approve'
      process_requests(:update?, :approval_failed) do |request|
        next unless request.pending?

        request.approved!
        CustomEmoji.create!(shortcode: request.shortcode, image: request.image)
        log_action :approve, request
      end
    when 'reject'
      process_requests(:update?, :rejection_failed) do |request|
        next unless request.pending?

        request.rejected!
        log_action :reject, request
      end
    when 'delete'
      process_requests(:destroy?, :deletion_failed) do |request|
        request.destroy!
        log_action :destroy, request
      end
    else
      return no_requests_selected
    end

    errors.empty?
  end

  private

  def no_requests_selected
    errors.add(:base, I18n.t('settings.request_custom_emojis.errors.no_request_selected'))
    false
  end

  def request_custom_emojis
    @request_custom_emojis ||= RequestCustomEmoji.where(id: request_custom_emoji_ids).order(:id).to_a
  end

  def process_requests(permission, error_key)
    verify_authorization(permission)

    request_custom_emojis.each do |request|
      RequestCustomEmoji.transaction(requires_new: true) do
        # The requester may have withdrawn the submission since selection.
        locked_request = RequestCustomEmoji.lock.find_by(id: request.id)
        yield locked_request if locked_request
      end
    rescue ActiveRecord::RecordInvalid, ActiveRecord::RecordNotUnique, ActiveRecord::RecordNotDestroyed
      errors.add(:base, I18n.t("settings.request_custom_emojis.errors.#{error_key}", shortcode: request.shortcode))
    end
  end

  # Check the entire selection before making any changes.
  def verify_authorization(permission)
    request_custom_emojis.each { |request| authorize(request, permission) }
  end
end
