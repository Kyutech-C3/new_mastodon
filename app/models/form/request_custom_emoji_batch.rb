# frozen_string_literal: true

class Form::RequestCustomEmojiBatch < Form::BaseBatch
  attr_accessor :request_custom_emoji_ids

  def save
    return no_requests_selected if request_custom_emojis.empty?

    case action
    when 'approve'
      approve!
    when 'reject'
      reject!
    when 'delete'
      delete!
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

  def approve!
    verify_authorization(:update?)

    request_custom_emojis.each do |emoji_request|
      emoji_request.with_lock(requires_new: true) do
        next unless emoji_request.pending?

        emoji_request.approved!
        CustomEmoji.create!(shortcode: emoji_request.shortcode, image: emoji_request.image)
      end
    rescue ActiveRecord::RecordInvalid, ActiveRecord::RecordNotUnique
      errors.add(:base, I18n.t('settings.request_custom_emojis.errors.approval_failed', shortcode: emoji_request.shortcode))
    end
  end

  def reject!
    verify_authorization(:update?)

    request_custom_emojis.each do |emoji_request|
      emoji_request.with_lock { emoji_request.rejected! if emoji_request.pending? }
    end
  end

  def delete!
    verify_authorization(:destroy?)

    request_custom_emojis.each(&:destroy!)
  end

  def verify_authorization(permission)
    request_custom_emojis.each { |emoji_request| authorize(emoji_request, permission) }
  end
end
