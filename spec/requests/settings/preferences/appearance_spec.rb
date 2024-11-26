# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Settings Preferences Appearance' do
  describe 'GET /settings/preferences/appearance' do
    let(:user) { Fabricate(:user) }

    before { sign_in user }

    %w(suumo gruvbox c3).product(%w(light dark auto)).each do |theme, scheme|
      it "renders #{theme} in dark mode when the saved mode is #{scheme}" do
        user.settings.update('theme' => theme, 'web.color_scheme' => scheme)

        get settings_preferences_appearance_path

        expect(response).to have_http_status(200)
        document = response.parsed_body
        html = document.at_css('html')
        expect(html['data-theme']).to eq(theme)
        expect(html['data-color-scheme']).to eq('dark')
        expect(html['data-system-theme']).to be_nil
        expect(document.css('meta[name="theme-color"]').pluck('content')).to eq([Themes::THEME_COLORS[:dark]])
      end
    end

    it 'uses the saved light mode for the default theme' do
      user.settings.update('theme' => 'default', 'web.color_scheme' => 'light')

      get settings_preferences_appearance_path

      expect(response.parsed_body.at_css('html')['data-color-scheme']).to eq('light')
    end
  end

  describe 'PUT /settings/preferences/appearance' do
    before { sign_in Fabricate(:user) }

    it 'gracefully handles invalid nested params' do
      put settings_preferences_appearance_path(user: 'invalid')

      expect(response)
        .to have_http_status(400)
    end
  end
end
