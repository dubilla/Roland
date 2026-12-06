require "capybara/cuprite"

Capybara.register_driver :cuprite do |app|
  Capybara::Cuprite::Driver.new(app, window_size: [390, 844], process_timeout: 20, timeout: 10, headless: ENV["HEADLESS"] != "0")
end

Capybara.javascript_driver = :cuprite
Capybara.automatic_label_click = true
