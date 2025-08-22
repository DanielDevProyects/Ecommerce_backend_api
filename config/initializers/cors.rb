Rails.application.config.middleware.insert_before 0, Rack::Cors do
  allow do
    origins 'https://www.frontend.com', 'http://localhost:3002'

    resource '*',
      headers: :any,
      methods: [:get, :post, :put, :patch, :delete, :options, :head],
      credentials: true
  end
end