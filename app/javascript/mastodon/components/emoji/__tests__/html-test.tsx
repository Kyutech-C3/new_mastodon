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
  it.each([
    ['<p>:custom:　:custom:&nbsp;</p>', [true, true]],
    ['<p>text<br>:custom:</p>', [true]],
    ['<p>:custom:</p><p>text :custom:</p>', [true, false]],
    ['<p>text <strong>:custom:</strong></p>', [true]],
    ['<p>:custom: text</p>', [false]],
  ] as const)(
    'sizes custom emoji per text node in %s',
    (htmlString, expected) => {
      const { getAllByRole } = render(
        <EmojiHTML
          emojiOnlyClassName='large-emoji'
          htmlString={htmlString}
          extraEmojis={extraEmojis}
        />,
      );

      const images = getAllByRole('img', { name: ':custom:' });
      expect(
        images.map((img) => img.classList.contains('large-emoji')),
      ).toEqual(expected);
    },
  );

  it('keeps the usual size outside status content', () => {
    const { getByRole } = render(
      <EmojiHTML htmlString=':custom:' extraEmojis={extraEmojis} />,
    );

    expect(getByRole('img').className).toBe('emojione custom-emoji');
  });
});
