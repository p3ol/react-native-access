[![CI](https://github.com/p3ol/react-native-access/actions/workflows/ci.yml/badge.svg?branch=master)](https://github.com/p3ol/react-native-access/actions/workflows/ci.yml)

# Poool Access - React Native SDK

> The easiest way to add Poool Access to your React Native app ✨

## Requirements

- React Native with New Arch (0.82+)
- React Native Permissions >= 5.3.0 (not tested on older versions) (see [react-native-permissions' setup](https://github.com/zoontek/react-native-permissions) for more details)
- Android SDK >= 36 (build), 24 (min)
- iOS >= 15.0 (build), 13.0 (min)

## Compatibility table

| React Native version | @poool/react-native-access version |
| ------------------- | --------------------------------- |
| >= 0.82            | >= 1.1.0                          |
| >= 0.79 & < 0.82   | <= 1.0.6                          |

## Installation

```bash
yarn add @poool/react-native-access react-native-permissions
```

⚠ **Important**: This package is a wrapper that requires native Poool SDKs to be linked to your project. React Native does it automatically for you, but if you encounter any issues, please refer to the [React Native documentation](https://reactnative.dev/docs/linking-libraries-ios) about linking native libraries.

### Additional step for iOS

After installing dependencies, add the necessary [ReactNativePermission config](https://github.com/zoontek/react-native-permissions/blob/master/README.md#ios) to your Podfile and request the `AppTrackingTransparency` permission:

```ruby
setup_permissions([
  'AppTrackingTransparency',
])
```

And reinstall pods:
```bash
cd ios && pod install
```

## Usage

```jsx
import { useCallback, useEffect } from 'react';
import { SafeAreaView, Text } from 'react-native';
import { PERMISSIONS, request } from 'react-native-permissions';
import {
  AccessContext,
  Snippet,
  RestrictedContent,
  Paywall,
} from '@poool/react-native-access';

export default () => {
  const init = useCallback(async () => {
    if (Platform.OS === 'ios') {
      await request(PERMISSIONS.IOS.APP_TRACKING_TRANSPARENCY);
    }
  }, []);

  useEffect(() => {
    init();
  }, [init]);

  return (
    <SafeAreaView>
      { /*
        Wrap everything with our AccessContext component
      */ }
      <AccessContext
        appId="insert_your_app_id"
        config={{ cookiesEnabled: true }}
      >
        { /*
          Place your snippet & restricted content where you want them to be
          */ }
        <Snippet>
          <Text>Synopsis</Text>
        </Snippet>
        <RestrictedContent>
          <Text>Full content</Text>
        </RestrictedContent>

        { /*
          Place our <Paywall /> component where you want your paywall to be
          displayed
        */ }
        <Paywall />
      </AccessContext>
    </SafeAreaView>
  );
};
```

## Documentation

### `<AccessContext />`

#### Props

- `appId` {`String`} Your Poool App ID
- `config` {`Object`} (optional) Default paywall config (see the [configuration](https://poool.dev/docs/javascript/access/configuration) documentation).
- `styles` {`Object`} (optional) Default paywall styles (see the [styles](https://poool.dev/docs/javascript/access/appearances) documentation).
- `texts` {`Object`} (optional) Default paywall texts (see the [texts](https://poool.dev/docs/javascript/access/texts) documentation).
- `variables` {`Object`} (optional) Paywall variables (see the [variables](https://poool.dev/docs/javascript/access/variables) documentation).

### `<RestrictedContent />`

#### Props

- `id` {`String`} (optional, default: null) Paywall id

### `<Snippet />`

#### Props

- `id` {`String`} (optional, default: null) Paywall id

### `<Paywall />`

#### Props

- `id` {`String`} (optional, default: null) Paywall id: used to link the paywall release event to the corresponding snippet/restricted content
- `displayMode` {`String`} (optional, default: `'default'`) Display mode of the paywall (supported modes: `default`, `bottom-sheet`)
- `pageType` {`String`} (optional, default: `'premium'`) Current page type (supported types: `page`, `premium`, `free`)
- `config` {`Object`} (optional) Paywall config (see the [configuration](https://poool.dev/docs/javascript/access/configuration) documentation).
- `styles` {`Object`} (optional) Paywall styles (see the [styles](https://poool.dev//docs/javascript/access/appearances) documentation).
- `texts` {`Object`} (optional) Paywall texts (see the [texts](https://poool.dev/docs/javascript/access/texts) documentation).
- `variables` {`Object`} (optional) Paywall variables (see the [variables](https://poool.dev/docs/javascript/access/variables) documentation).
- `on*` {`Function`} (optional) Event listeners (see the [events](https://poool.dev/docs/javascript/access/events) documentation).

### Widget language on iOS

Set `config={{ locale: 'en' }}` or `config={{ locale: 'fr' }}` on `AccessContext` or
`Paywall` to choose the SDK's built-in widget texts. The default is `fr`. A regional
locale such as `fr-CH` uses its language's catalog. A missing catalog leaves the
SDK's normal fallback in place.

This does not change the app's language or require `CFBundleLocalizations`. Your
`texts` still override the built-in strings, and [Dashboard texts](https://www.poool.dev/en/docs/access/ios/texts)
keep their normal priority.

### useAccess()

Can be used to retrieve some properties from the current access context.

#### Returns

- `appId` {`String`} Current app ID
- `config` {`Object`} Current access context config
- `texts` {`Object`} Current access context texts
- `styles` {`Object`} Current access context styles
- `variables` {`Object`} Current access context variables

#### Example

```js
const { appId } = useAccess();
```

## Contributing

[![](https://contrib.rocks/image?repo=p3ol/react-native-access)](https://github.com/p3ol/react-native-access/graphs/contributors)

Please check the [CONTRIBUTING.md](https://github.com/p3ol/react-native-access/blob/master/CONTRIBUTING.md) doc for contribution guidelines.


## Development

Install dependencies:

```bash
yarn install
```

(Optional-iOS Only) Install pods:

```bash
npx pod-install example/ios
```

Run examples:

```bash
yarn example ios
```

or

```bash
yarn example android
```

### Known issues

#### `yarn example android` fails with `command "node" failed`

- Stop all gradlew daemons: `cd example/android && ./gradlew --stop`
- Ensure the right node version is selected `nvm use`
- Run `yarn example android` again

#### Cannot gradle sync for an unknown reason

- Stop all gradlew daemons: `cd example/android && ./gradlew --stop`
- Retry

## License

This software is licensed under [MIT](https://github.com/p3ol/react-native-access/blob/master/LICENSE).
