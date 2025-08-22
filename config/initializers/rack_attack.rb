class Rack::Attack
  
  throttle('req/ip', limit: 50, period: 1.minute) do |req|
    req.ip
  end

  
  # Limit the number of requests to the API endpoints
  throttle('api/most_purchased_by_category', limit: 10, period: 1.minute) do |req|
    if req.path == '/api/products/most_purchased_by_category' && req.get?
      req.ip
    end
  end

  throttle('api/most_collected_by_category', limit: 10, period: 1.minute) do |req|
    if req.path == '/api/products/most_collected_by_category' && req.get?
      req.ip
    end
  end

  throttle('api/list_purchases_by_admin', limit: 5, period: 1.minute) do |req|
    if req.path == '/api/purchases/list_purchases_by_admin' && req.get?
      req.ip
    end
  end
  
  throttle('api/list_purchases_count_by_granularity', limit: 5, period: 1.minute) do |req|
    if req.path == '/api/purchases/list_purchases_count_by_granularity' && req.get?
      req.ip
    end
  end

end