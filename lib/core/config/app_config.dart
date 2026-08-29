enum Environments { DEVELOPMENT, UAT, PRO }

class APIConfig {
  static Environments? environmentBuild;
  static String countryCode =
      'IN'; // ADDED: To switch between India (IN) and KSA (SA)

  static String urlsConfig() {
    switch (environmentBuild) {
      case Environments.DEVELOPMENT:
        return "https://staging.eatathome.in/app/api/";
      case Environments.UAT:
        return "https://staging.eatathome.in/app/api/";
      case Environments.PRO:
        return "https://eatathome.in/app/api/";
      default:
        return "https://eatathome.in/app/api/";
    }
  }

  static String environmentConfig() {
    switch (environmentBuild) {
      case Environments.DEVELOPMENT:
        return "DEVELOPMENT";
      case Environments.UAT:
        return "UAT";
      case Environments.PRO:
        return "PRO";
      default:
        return "UAT";
    }
  }

  static String cashfreeUrl() {
    switch (environmentBuild) {
      case Environments.DEVELOPMENT:
        return "https://sandbox.cashfree.com/pg/orders";
      case Environments.UAT:
        return "https://sandbox.cashfree.com/pg/orders";
      case Environments.PRO:
        return "https://api.cashfree.com/pg/orders";
      default:
        return "https://api.cashfree.com/pg/orders";
    }
  }

  // ADDED: Cashfree headers for test and production
  static Map<String, String> cashfreeHeaders() {
    switch (environmentBuild) {
      case Environments.DEVELOPMENT:
      case Environments.UAT:
        return {
          'Content-Type': 'application/json',
          'x-client-id': "TEST1018217716c6cced13c04dea8a6677128101",
          'x-client-secret':
              "cfsk_ma_test_f5a5b1ce6bac1a66e650df742cbe5b81_405dde89",
          'x-api-version': '2022-09-01',
          'x-request-id': 'eatathome',
        };
      case Environments.PRO:
        return {
          'Content-Type': 'application/json',
          'x-client-id': "67575294a00758bd8adf9b0dd5257576",
          'x-client-secret':
              "cfsk_ma_prod_3a62869dc71bc6a84e26bbc43aa54d2c_64dfe275",
          'x-api-version': '2022-09-01',
          'x-request-id': 'eatathome',
        };
      default:
        return {
          'Content-Type': 'application/json',
          'x-client-id': "TEST1018217716c6cced13c04dea8a6677128101",
          'x-client-secret':
              "cfsk_ma_test_f5a5b1ce6bac1a66e650df742cbe5b81_405dde89",
          'x-api-version': '2022-09-01',
          'x-request-id': 'eatathome',
        };
    }
  }

  // Freshchat credentials
  static const String freshchatAppId =
      'ccd5820a-d45f-4698-8c06-81be62a9b153'; // Replace with actual app ID
  static const String freshchatAppKey =
      '32d74b1d-29ff-40ed-9355-2b97c0b20670'; // Replace with actual app key
  static const String freshchatDomain = 'msdk.in.freshchat.com';

  // PayTabs credentials for KSA
  static const String paytabsProfileId = '118570'; // From PayTabs dashboard
  static const String paytabsServerKey =
      'SLJNKWKMNB-JL2MWMH2ZZ-6LJMZMTJMZ'; // From PayTabs dashboard
  static const String paytabsClientKey =
      'CHKM7K-RP7K6B-MNVNHM-R2977R'; // From PayTabs dashboard
  static const String paytabsApplePayIdentifier =
      'YOUR_APPLE_PAY_MERCHANT_ID'; // From Apple Developer

  // Facebook App Events credentials
  static const String facebookAppId = '1575435929828967';
  static const String facebookClientToken = '3d7fb7135a462f84c846768f570a7913';
}
