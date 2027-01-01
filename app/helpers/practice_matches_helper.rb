module PracticeMatchesHelper
  WDAYS = %w[日 月 火 水 木 金 土].freeze

  # 電光掲示板風の日付ブロック
  # dim_past: 過ぎた日付を薄くする（日記では薄くしない）
  def match_scoreboard(date, dim_past: true)
    past = dim_past && date.present? && date < Date.current
    content_tag(:div, class: ["pm-score", ("is-past" if past)].compact.join(" "), aria: { label: date ? "#{date.month}月#{date.day}日" : "日程未定" }) do
      if date.present?
        safe_join([
          content_tag(:span, "#{date.month}月", class: "pm-score-month"),
          content_tag(:span, date.day, class: "pm-score-day"),
          content_tag(:span, "(#{WDAYS[date.wday]})", class: "pm-score-wday")
        ])
      else
        content_tag(:span, "日程未定", class: "pm-score-none")
      end
    end
  end

  # 都道府県・市区町村・場所をつなげた表示
  def match_location(practice_match)
    area = (practice_match.prefecture_tags.map(&:name) + practice_match.city_tags.map(&:name)).join(" ")
    [area.presence, practice_match.place.presence].compact.join("・").presence || "場所未定"
  end
end
