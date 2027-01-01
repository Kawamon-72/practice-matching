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

  def diary_visibility_badge(diary)
    if diary.is_public?
      tag.span(class: "pm-vis is-public") { safe_join([tag.i(class: "fas fa-globe-asia"), " 公開"]) }
    else
      tag.span(class: "pm-vis") { safe_join([tag.i(class: "fas fa-lock"), " 自分だけ"]) }
    end
  end
end
