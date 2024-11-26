import { FormattedMessage } from 'react-intl';

import classes from './literacy_caution.module.scss';

export const LiteracyCaution = () => (
  <p className={classes.root}>
    <FormattedMessage
      id='custom.caution_message'
      defaultMessage={
        'All content posted to this Mastodon instance as public or unlisted can be viewed by anyone on the internet.\nPlease exercise caution regarding online etiquette, including the handling of personal information and copyright, when posting.'
      }
    />
  </p>
);
