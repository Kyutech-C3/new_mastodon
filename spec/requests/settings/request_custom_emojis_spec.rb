# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Custom emoji requests' do
  let(:requester) { Fabricate(:user) }
  let(:emoji_request) do
    RequestCustomEmoji.create!(account: requester.account, shortcode: 'requested_emoji', image: file_fixture('emojo.png').open)
  end

  describe 'submitting a request' do
    before { sign_in requester }

    it 'shows requester submissions in the settings page' do
      emoji_request

      get settings_request_custom_emojis_path

      expect(response).to have_http_status(200)
      expect(response.body).to have_text(':requested_emoji:')
    end

    it 'stores a pending request for the signed-in account' do
      post settings_request_custom_emojis_path, params: {
        request_custom_emoji: { shortcode: 'new_emoji', image: fixture_file_upload('emojo.png', 'image/png') },
      }

      expect(response).to redirect_to(settings_request_custom_emojis_path)
      expect(RequestCustomEmoji.find_by!(shortcode: 'new_emoji')).to be_pending
      expect(RequestCustomEmoji.find_by!(shortcode: 'new_emoji').account).to eq(requester.account)
    end

    it 'renders an error for an existing local shortcode' do
      Fabricate(:custom_emoji, shortcode: 'used_emoji')

      post settings_request_custom_emojis_path, params: {
        request_custom_emoji: { shortcode: 'used_emoji', image: fixture_file_upload('emojo.png', 'image/png') },
      }

      expect(response).to have_http_status(422)
      expect(RequestCustomEmoji.exists?(shortcode: 'used_emoji')).to be(false)
    end
  end

  describe 'approving and rejecting requests' do
    context 'with permission to manage custom emoji' do
      before { sign_in Fabricate(:admin_user) }

      it 'registers the emoji and approves the request only once' do
        expect do
          submit_batch(:approve, emoji_request)
          submit_batch(:approve, emoji_request)
        end.to change(CustomEmoji.local, :count).by(1)

        expect(emoji_request.reload).to be_approved
        expect(CustomEmoji.local.exists?(shortcode: emoji_request.shortcode)).to be(true)
      end

      it 'leaves the request pending when the emoji cannot be registered' do
        Fabricate(:custom_emoji, shortcode: emoji_request.shortcode)

        expect { submit_batch(:approve, emoji_request) }.to_not change(CustomEmoji.local, :count)

        expect(emoji_request.reload).to be_pending
        expect(flash[:alert]).to include(emoji_request.shortcode)
      end

      it 'rejects a pending request without registering the emoji' do
        expect { submit_batch(:reject, emoji_request) }.to_not change(CustomEmoji.local, :count)

        expect(emoji_request.reload).to be_rejected
      end
    end

    context 'without permission to manage custom emoji' do
      before { sign_in requester }

      it 'does not let a requester approve their own request' do
        expect { submit_batch(:approve, emoji_request) }.to_not change(CustomEmoji.local, :count)

        expect(emoji_request.reload).to be_pending
      end
    end
  end

  describe 'deleting requests' do
    it 'lets the requester delete their own request' do
      sign_in requester
      emoji_request

      expect { submit_batch(:delete, emoji_request) }.to change(RequestCustomEmoji, :count).by(-1)
    end

    it 'does not let another account delete a request' do
      sign_in Fabricate(:user)
      emoji_request

      expect { submit_batch(:delete, emoji_request) }.to_not change(RequestCustomEmoji, :count)
    end
  end

  def submit_batch(action, emoji_request)
    post batch_settings_request_custom_emojis_path, params: {
      action => '1',
      :form_request_custom_emoji_batch => { request_custom_emoji_ids: [emoji_request.id] },
    }
  end
end
