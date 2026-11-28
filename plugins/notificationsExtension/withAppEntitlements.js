const {withEntitlementsPlist} = require('expo/config-plugins')

const withAppEntitlements = config => {
  return withEntitlementsPlist(config, async config => {
    config.modResults['com.apple.security.application-groups'] = [
      process.env.APP_GROUP_IDENTIFIER ?? 'group.app.bsky',
    ]
    return config
  })
}

module.exports = {withAppEntitlements}
