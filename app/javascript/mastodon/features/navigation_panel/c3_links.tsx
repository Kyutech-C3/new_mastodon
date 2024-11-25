import { FormattedMessage } from 'react-intl';

import c3Logo from '@/images/icons/c3.svg';
import toyboxLogo from '@/images/icons/toybox.svg';
import { c3OfficialSiteUrl, c3ToyboxUrl } from '@/mastodon/initial_state';

import { MiniNavigationLink, NavigationLink } from './navigation_link';

const links = [
  {
    href: c3OfficialSiteUrl,
    icon: () => <img src={c3Logo} width={20} height={20} alt='' />,
    label: (
      <FormattedMessage
        id='external_url.official_site'
        defaultMessage='C3 Official Site'
      />
    ),
  },
  {
    href: c3ToyboxUrl,
    icon: () => <img src={toyboxLogo} width={20} height={20} alt='' />,
    label: (
      <FormattedMessage id='external_url.toybox' defaultMessage='ToyBox' />
    ),
  },
].filter(({ href }) => href);

export const C3Links: React.FC<{ collapsed?: boolean }> = ({ collapsed }) =>
  links.map(({ href, icon, label }, index) => {
    const props = {
      as: 'a' as const,
      href,
      icon,
      target: '_blank',
      rel: 'noopener noreferrer',
    };

    return collapsed ? (
      <li key={href}>
        <MiniNavigationLink {...props} tooltipPlacement='right'>
          {label}
        </MiniNavigationLink>
      </li>
    ) : (
      <NavigationLink key={href} {...props} withDivider={index === 0}>
        {label}
      </NavigationLink>
    );
  });
