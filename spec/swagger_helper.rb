# frozen_string_literal: true

require 'rails_helper'

RSpec.configure do |config|
  # Specify a root folder where Swagger JSON files are generated
  # NOTE: If you're using the rswag-api gem, you'll need to ensure
  # that it's configured to serve Swagger from the same folder
  config.swagger_root = Rails.root.join('swagger').to_s

  # Define one or more Swagger documents and provide global metadata for each one
  # When you run the 'rswag:specs:swaggerize' rake task, the complete Swagger will
  # be generated at the specified location under the swagger_root.
  # config.swagger_docs = {
  #   'v1/swagger.yaml' => {
  #     openapi: '3.0.1',
  #     info: {
  #       title: 'API V1',
  #       version: 'v1'
  #     },
  #     paths: {},
  #     components: {
  #       securitySchemes: {
  #         bearerAuth: {
  #           type: :http,
  #           scheme: :bearer,
  #           bearerFormat: :JWT
  #         }
  #       }
  #     },
  #     security: [
  #       {
  #         bearerAuth: []
  #       }
  #     ]
  #   }
  # }

  config.swagger_docs = {
    'v1/swagger.yaml' => {
      openapi: '3.0.1',
      info: {
        title: 'E-commerce API',
        version: 'v1'
      },
      components: {
        securitySchemes: {
          bearerAuth: {
            type: :http,
            scheme: :bearer,
            bearerFormat: :JWT
          }
        }
      },
      security: [
        {
          bearerAuth: []
        }
      ]
    }
  }

  # Specify the format of the output Swagger file when running 'rswag:specs:swaggerize'.
  # The swagger_docs configuration option has the key expanded to include the
  # file extension for the loaded specification. Valid values are :yaml and :json.
  # NOTE: If you're using the rswag-api gem, you'll need to ensure
  # that it's configured to serve Swagger from the same folder
  config.swagger_format = :yaml
end
