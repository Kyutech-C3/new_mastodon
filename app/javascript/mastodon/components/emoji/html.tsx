import { useMemo } from 'react';

import classNames from 'classnames';

import type { CustomEmojiMapArg } from '@/mastodon/features/emoji/types';
import type {
  OnAttributeHandler,
  OnElementHandler,
} from '@/mastodon/utils/html';
import { htmlStringToComponents } from '@/mastodon/utils/html';
import type { PolymorphicProps } from '@/types/polymorphic';

import { AnimateEmojiProvider, CustomEmojiProvider } from './context';
import { textToEmojis } from './index';

export interface EmojiHTMLProps<
  Arg extends Record<string, unknown> = Record<string, unknown>,
> {
  htmlString: string;
  extraEmojis?: CustomEmojiMapArg;
  emojiOnlyClassName?: string;
  className?: string;
  onElement?: OnElementHandler<Arg>;
  onAttribute?: OnAttributeHandler<Arg>;
  extraArgs?: Arg;
}

export const EmojiHTML = <
  As extends React.ElementType = 'div',
  Arg extends Record<string, unknown> = Record<string, unknown>,
>({
  extraEmojis,
  emojiOnlyClassName,
  className,
  htmlString,
  onElement,
  onAttribute,
  extraArgs,
  children,
  ...props
}: PolymorphicProps<EmojiHTMLProps<Arg>, As>) => {
  const { contents, emojiOnly } = useMemo(() => {
    const textChunks: ReturnType<typeof textToEmojis>[] = [];

    const contents = htmlStringToComponents(htmlString, {
      onText: (text) => {
        const nodes = textToEmojis(text);
        if (emojiOnlyClassName) {
          textChunks.push(nodes);
        }
        return nodes;
      },
      onElement,
      onAttribute,
      extraArgs,
    });

    const textNodes = textChunks.flat();
    const hasEmoji = textNodes.some((node) => typeof node !== 'string');
    const hasText = textNodes.some(
      (node) => typeof node === 'string' && node.trim().length > 0,
    );
    return { contents, emojiOnly: hasEmoji && !hasText };
  }, [emojiOnlyClassName, extraArgs, htmlString, onAttribute, onElement]);

  return (
    <CustomEmojiProvider emojis={extraEmojis}>
      <AnimateEmojiProvider
        {...props}
        className={
          emojiOnly ? classNames(className, emojiOnlyClassName) : className
        }
      >
        {contents}

        {children}
      </AnimateEmojiProvider>
    </CustomEmojiProvider>
  );
};
