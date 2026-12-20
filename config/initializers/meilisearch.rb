Meilisearch::Rails.configuration = {
  meilisearch_url: ENV.fetch('MEILISEARCH_HOST', 'http://localhost:7700'),
  meilisearch_api_key: ENV.fetch('MEILI_MASTER_KEY', 'VOTRE_CLE_MASTER'),
  timeout: 2,
  max_retries: 1,
  index_uid: ->(index_name) { "#{Rails.application.class.module_parent_name.underscore}_#{Rails.env}_#{index_name}" }
}
