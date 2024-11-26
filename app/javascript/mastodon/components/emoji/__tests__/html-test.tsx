import { render } from '@testing-library/react';

import { EmojiHTML } from '../html';

vi.mock(import('@/mastodon/features/emoji/mode'), async (importOriginal) => {
  const original = await importOriginal();

  return {
    ...original,
    useEmojiAppState: () => ({
      currentLocale: 'en',
      mode: 'twemoji',
      darkTheme: false,
      assetHost: '',
    }),
  };
});

const extraEmojis = [
  {
    shortcode: 'custom',
    url: '/custom-emoji.gif',
    static_url: '/custom-emoji.png',
  },
];

describe('EmojiHTML', () => {
  it('adds the opt-in class when all visible text consists of emoji and whitespace', () => {
    const { getByTestId, getAllByRole } = render(
      <EmojiHTML
        data-testid='content'
        className='content'
        emojiOnlyClassName='large-emoji'
        htmlString='<p>:custom:</p><p><strong>:custom:</strong>&nbsp;</p>'
        extraEmojis={extraEmojis}
      />,
    );

    expect(getByTestId('content').classList.contains('content')).toBe(true);
    expect(getByTestId('content').classList.contains('large-emoji')).toBe(true);
    expect(getAllByRole('img', { name: ':custom:' })).toHaveLength(2);
  });

  it.each(['<p>:custom:</p><p>text</p>', '<p>&nbsp;</p>'])(
    'keeps the usual presentation for %s',
    (htmlString) => {
      const { getByTestId } = render(
        <EmojiHTML
          data-testid='content'
          emojiOnlyClassName='large-emoji'
          htmlString={htmlString}
          extraEmojis={extraEmojis}
        />,
      );

      expect(getByTestId('content').classList.contains('large-emoji')).toBe(
        false,
      );
    },
  );
});
