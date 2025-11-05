require 'httparty'
require 'json'
require 'active_support/core_ext/string/inflections' # singularize/underscore/camelize used

API_BASE_DEFAULT =  'http://localhost:3000'

Given(/^the API base is "(.*)"$/) do |base|
  @api_base = base
end

Given(/^the following (.+) exist:$/) do |resource, table|
  # resource will be like "courses", "lessons", "users", etc.
  model_name = resource.to_s.singularize.camelize
  model_klass = Object.const_get(model_name)
  table.hashes.each do |attrs|
    # convert snake_case keys to symbols if necessary and allow numeric id fields
    model_klass.create!(attrs.transform_keys(&:to_s))
  end
end

When(/^I request (GET|DELETE) "(.*)"$/) do |method, path|
  base = @api_base || API_BASE_DEFAULT
  url = "#{base}#{path}"
  headers = { 'Accept' => 'application/json' }
  @last_response = HTTParty.send(method.downcase, url, headers: headers)
end

# When(/^I send (POST|PUT|PATCH) "(.*)" with body:$/) do |method, path, body|
#   base = @api_base || API_BASE_DEFAULT
#   url = "#{base}#{path}"
#   headers = { 'Content-Type' => 'application/json', 'Accept' => 'application/json' }
#   json = JSON.parse(body) rescue body
#   @last_response = HTTParty.send(method.downcase, url, body: json.to_json, headers: headers)
# end

Then(/^the response status should be (\d+)$/) do |expected_status|
  actual = @last_response && @last_response.code
  unless actual == expected_status.to_i
    raise "Expected status #{expected_status} but got #{actual.inspect}; body: #{@last_response&.body}"
  end
end

Then(/^the response should contain "(.*)"$/) do |expected_text|
  body = @last_response && @last_response.body.to_s
  unless body&.include?(expected_text)
    raise "Expected response body to include #{expected_text.inspect}, body was: #{body.inspect}"
  end
end

Then(/^the JSON response should contain at least (\d+) items$/) do |count|
  body = @last_response && @last_response.body.to_s
  parsed = JSON.parse(body) rescue []
  unless parsed.is_a?(Array) && parsed.length >= count.to_i
    raise "Expected JSON array with at least #{count} items, got: #{parsed.inspect}"
  end
end

When(/^I parse the JSON response and save "(.*)" as "(.*)"$/) do |json_key, var_name|
  body = @last_response && @last_response.body.to_s
  parsed = JSON.parse(body) rescue {}
  value = parsed[json_key]
  raise "JSON key #{json_key} not found in response" if value.nil?
  (@saved ||= {})[var_name] = value
end

# When(/^I send (POST|PUT|PATCH) "(.*)" with body:$/) do |method, path, body|
#   # duplicate definition resolved by using same name; keep the implementation above.
#   # (This block intentionally left to avoid duplicate step definitions errors.)
#   raise 'duplicate step defined; use existing implementation'
# end

# # interpolation helper for paths using saved variables
# When(/^I request (GET|DELETE) "(.*)"$/) do |method, path|
#   path = path.gsub(/\#\{(.+?)\}/) { (@saved || {})[$1] || "" }
#   base = @api_base || API_BASE_DEFAULT
#   url = "#{base}#{path}"
#   headers = { 'Accept' => 'application/json' }
#   @last_response = HTTParty.send(method.downcase, url, headers: headers)
# end

When(/^I send (POST|PUT|PATCH) "(.*)" with body:$/) do |method, path, body|
  path = path.gsub(/\#\{(.+?)\}/) { (@saved || {})[$1] || "" }
  base = @api_base || API_BASE_DEFAULT
  url = "#{base}#{path}"
  headers = { 'Content-Type' => 'application/json', 'Accept' => 'application/json' }
  json = JSON.parse(body) rescue body
  @last_response = HTTParty.send(method.downcase, url, body: json.to_json, headers: headers)
end