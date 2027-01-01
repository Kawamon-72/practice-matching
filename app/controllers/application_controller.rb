class ApplicationController < ActionController::Base
  # Only allow modern browsers supporting webp images, web push, badges, import maps, CSS nesting, and CSS :has.
  allow_browser versions: :modern
  # notice / alert に加えて success / danger もお知らせとして使えるようにする
  add_flash_types :success, :danger
  before_action :require_login
  skip_before_action :require_login, if: :high_voltage_page?
  
  private

  # 元の画面に戻す。Sorcery が redirect_back_or_to を上書きしていて、
  # Rails の redirect_back を使うと status などがお知らせ（flash）に混ざるため、こちらを使う
  def redirect_back_to(fallback, **options)
    referer = request.referer
    same_host = referer.present? && (URI.parse(referer).host rescue nil) == request.host
    redirect_to (same_host ? referer : fallback), status: :see_other, **options
  end

  def high_voltage_page?
    controller_path == 'high_voltage/pages'
  end

  def not_authenticated
    redirect_to login_path
  end
end
