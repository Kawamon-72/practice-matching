module UsersHelper
  # 丸いアイコン（画像がなければ名前の1文字目）
  def user_avatar(user, css: "pm-avatar pm-avatar-s")
    profile = user&.profile
    if profile&.avatar.present?
      image_tag profile.avatar.url, class: css, alt: ""
    else
      tag.span((user&.display_name.to_s.first.presence || "?"), class: css, aria: { hidden: true })
    end
  end
end
