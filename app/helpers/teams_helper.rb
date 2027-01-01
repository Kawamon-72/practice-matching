module TeamsHelper
  # チームの写真（なければ頭文字の四角）
  def team_mark(team, size: nil)
    css = ["pm-team-mark", ("is-#{size}" if size)].compact.join(" ")
    if team.image.attached?
      image_tag url_for(team.image), class: "#{css} has-image", alt: ""
    else
      tag.span(team.name.to_s.first, class: css, aria: { hidden: true })
    end
  end
end
