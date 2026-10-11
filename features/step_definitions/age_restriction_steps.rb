Given(/^today is "([^"]*)"$/) do |date|
  page.driver.get('/health/date', date:)
end
