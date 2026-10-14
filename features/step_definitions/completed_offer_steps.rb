When('I press the button Complete') do
  click_link 'Mark as completed'
end

When('I confirm the operation') do
  click_button('Confirm')
end

When('I mark the offer as completed') do
  click_link 'Mark as completed'
  click_button('Confirm')
end

When('I cancel the operation') do
  click_link 'Cancel'
end

Then('the offer is marked as completed') do
  row = find('tr:has(td)')
  expect(row).to have_css('td:nth-child(5)', text: 'Completed')
end

Then('the offer is not marked as completed') do
  row = find('tr:has(td)')
  expect(row).to have_css('td:nth-child(5)', text: 'Active')
end

Then('the offer should not be displayed') do
  expect(page).to have_css('table tbody tr', count: 0)
end

Then('the Edit and Activate buttons disappear') do
  actions = find('tr:has(td)').find('td:last-child')

  expect(actions).not_to have_button('Edit')
  expect(actions).not_to have_button('Activate')
end
