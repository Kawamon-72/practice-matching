module DiariesHelper
  def diary_author_name(user)
    user.profile&.name.presence || "名前未設定"
  end

  # 写真は画像、動画は再生できるプレーヤーで表示
  def diary_media_tag(attachment, controls: true)
    if attachment.video?
      video_tag url_for(attachment), controls: controls, preload: "metadata", playsinline: true, muted: !controls,
                class: "pm-media-item", aria: { label: "練習の動画" }
    else
      image_tag url_for(attachment), class: "pm-media-item", alt: "練習の写真", loading: "lazy"
    end
  end

  def diary_visibility_label(diary)
    if diary.is_public?
      safe_join([tag.i(class: "fas fa-globe-asia"), " 公開"])
    else
      safe_join([tag.i(class: "fas fa-lock"), diary.team_post? ? " メンバーだけ" : " 自分だけ"])
    end
  end

  def diary_visibility_badge(diary)
    tag.span(diary_visibility_label(diary), class: "pm-vis #{'is-public' if diary.is_public?}")
  end

  # 押すと公開・非公開が切り替わるボタン（編集できる人だけ）
  def diary_visibility_toggle(diary)
    next_label = diary.is_public? ? (diary.team_post? ? "メンバーだけに見える設定" : "自分だけに見える設定") : "公開"
    button_to visibility_diary_path(diary), method: :patch,
              class: "pm-vis pm-vis-toggle #{'is-public' if diary.is_public?}", form_class: "pm-vis-form",
              title: "押すと#{next_label}に変わります", aria: { label: "公開設定：押すと#{next_label}に変わります" } do
      safe_join([diary_visibility_label(diary), " ", tag.i(class: "fas fa-exchange-alt pm-vis-swap")])
    end
  end
end
