class Env {
  const Env._();

  static const name = String.fromEnvironment('ENV', defaultValue: 'dev');
  static const useFakes = bool.fromEnvironment(
    'USE_FAKES',
    defaultValue: false,
  );
  static const catalogueHost = String.fromEnvironment(
    'CATALOGUE_API_HOST',
    defaultValue: 'api.restcountries.com',
  );
  static const catalogueBasePath = String.fromEnvironment(
    'CATALOGUE_API_BASE_PATH',
    defaultValue: 'countries/v5',
  );
  static const restCountriesApiKey = String.fromEnvironment(
    'REST_COUNTRIES_API_KEY',
  );
  static const collectionHost = String.fromEnvironment(
    'COLLECTION_API_HOST',
    defaultValue: '6b198c12024dcaf4a4c26239.mockapi.io',
  );
  static const collectionBasePath = String.fromEnvironment(
    'COLLECTION_API_BASE_PATH',
    defaultValue: 'api/v1',
  );
  static String get host =>
      collectionHost.isEmpty ? catalogueHost : collectionHost;
}
