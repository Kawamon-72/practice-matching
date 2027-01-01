# SNSのシェアと、シェアしたときにSNSで表示されるカード（OGP）
module ShareHelper
  def share_links(url:, text:)
    u = ERB::Util.url_encode(url)
    t = ERB::Util.url_encode(text)
    {
      x: "https://twitter.com/intent/tweet?text=#{t}&url=#{u}",
      facebook: "https://www.facebook.com/sharer/sharer.php?u=#{u}",
      threads: "https://www.threads.net/intent/post?text=#{ERB::Util.url_encode("#{text}\n#{url}")}",
      line: "https://social-plugins.line.me/lineit/share?url=#{u}&text=#{t}"
    }
  end

  # <head> に入れる OGP・X カード用のタグ
  def og_tags(title:, description:, url: request.original_url, image: nil)
    image ||= "#{request.base_url}/icon.png"
    desc = description.to_s.squish.truncate(110)
    safe_join([
      tag.meta(property: "og:site_name", content: "Practice Matching"),
      tag.meta(property: "og:type", content: "article"),
      tag.meta(property: "og:title", content: title),
      tag.meta(property: "og:description", content: desc),
      tag.meta(property: "og:url", content: url),
      tag.meta(property: "og:image", content: image),
      tag.meta(name: "twitter:card", content: image.end_with?("/icon.png") ? "summary" : "summary_large_image"),
      tag.meta(name: "description", content: desc)
    ], "\n")
  end

  # 日記・投稿の画像（なければチームの写真）の絶対URL
  def diary_og_image(diary)
    photo = diary.media.find(&:image?)
    return rails_blob_url(photo) if photo
    return rails_blob_url(diary.team.image) if diary.team&.image&.attached?

    nil
  end
end
