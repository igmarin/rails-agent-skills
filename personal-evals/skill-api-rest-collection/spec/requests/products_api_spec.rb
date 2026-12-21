# frozen_string_literal: true

require 'rails_helper'

RSpec.describe 'Api::V1::Products' do
  let(:product) { Product.create!(name: 'Mug', price: 12.5, description: 'Stoneware') }

  describe 'GET /api/v1/products' do
    it 'returns the products' do
      product
      get '/api/v1/products'

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body.first).to include('id' => product.id, 'name' => 'Mug')
    end
  end

  describe 'GET /api/v1/products/:id' do
    it 'returns 404 for an unknown id' do
      get '/api/v1/products/0'

      expect(response).to have_http_status(:not_found)
      expect(response.parsed_body).to eq('error' => 'Product not found')
    end
  end

  describe 'POST /api/v1/products' do
    it 'creates a product' do
      post '/api/v1/products', params: { product: { name: 'Plate', price: 9.0 } }, as: :json

      expect(response).to have_http_status(:created)
    end
  end

  describe 'DELETE /api/v1/products/:id' do
    it 'returns no content' do
      delete "/api/v1/products/#{product.id}"

      expect(response).to have_http_status(:no_content)
    end
  end
end
