# frozen_string_literal: true

module Settings
  class RequestCustomEmojisController < BaseController
    include Authorization
    include AccountableConcern

    def index
      @can_manage_requests = policy(:custom_emoji).index?
      @requests = RequestCustomEmoji.includes(:account).order(:state, :shortcode, :id).page(params[:page])
      @form = Form::RequestCustomEmojiBatch.new
    end

    def new
      @emoji_request = RequestCustomEmoji.new
    end

    def create
      @emoji_request = RequestCustomEmoji.new(resource_params.merge(account: current_account))

      if @emoji_request.save
        log_action :create, @emoji_request
        redirect_to settings_request_custom_emojis_path, notice: t('settings.request_custom_emojis.created_msg')
      else
        render :new, status: 422
      end
    end

    def batch
      form = Form::RequestCustomEmojiBatch.new(batch_params.merge(current_account:, action: action_from_button))
      flash[:alert] = form.errors.full_messages.to_sentence unless form.save
    rescue ActionController::ParameterMissing
      flash[:alert] = t('settings.request_custom_emojis.errors.no_request_selected')
    rescue Mastodon::NotPermittedError
      flash[:alert] = t('admin.custom_emojis.not_permitted')
    ensure
      redirect_to settings_request_custom_emojis_path
    end

    private

    def resource_params
      params.expect(request_custom_emoji: [:shortcode, :image])
    end

    def batch_params
      params.expect(form_request_custom_emoji_batch: [request_custom_emoji_ids: []])
    end

    def action_from_button
      %w(approve reject delete).find { |action| params.key?(action) }
    end
  end
end
