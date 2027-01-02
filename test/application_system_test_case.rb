require "test_helper"

# Capybara 3.40 はテストの後片付けで Chrome に origin "*" を渡してデータを消すが、
# 新しい Chrome ではこれがエラーになる。代わりに Cookie（ログイン状態）を消す。
module ChromeStorageResetFix
  private

  def execute_cdp(cmd, **args)
    return browser.manage.delete_all_cookies if cmd == "Storage.clearDataForOrigin" && args[:origin] == "*"

    super
  end
end
Capybara::Selenium::Driver::ChromeDriver.prepend(ChromeStorageResetFix)

class ApplicationSystemTestCase < ActionDispatch::SystemTestCase
  driven_by :selenium, using: :headless_chrome, screen_size: [ 1400, 1400 ]
end
