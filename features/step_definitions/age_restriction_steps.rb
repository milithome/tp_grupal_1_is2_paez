Given(/^today is "([^"]*)"$/) do |date|
  page.driver.post('/date', date:)
end
