# 友達のおすすめを出す。
# 同じ競技・同じ年代・近い地域・共通の友達・最近の日記投稿を点数にして、高い順に並べる。
class FriendRecommender
  Result = Struct.new(:user, :score, :reasons)

  PREF_PATTERN = /(北海道|東京都|京都府|大阪府|.{2,3}県)/

  def initialize(viewer)
    @viewer = viewer
  end

  def call(limit: 20)
    my = profile_keys(@viewer)
    my_friends = @viewer.friend_ids
    friend_map = friends_of_candidates
    recent_ids = Diary.published.where(created_at: 14.days.ago..).distinct.pluck(:user_id)

    candidates.filter_map do |user|
      keys = profile_keys(user)
      score = 0
      reasons = []
      if (keys[:sports] & my[:sports]).any?
        score += 3
        reasons << "同じ競技"
      end
      if (keys[:genres] & my[:genres]).any?
        score += 2
        reasons << "同じ年代"
      end
      if my[:area].present? && keys[:area] == my[:area]
        score += 2
        reasons << "近くで活動"
      end
      mutual = (friend_map[user.id] || []) & my_friends
      if mutual.any?
        score += 2 * mutual.size
        reasons << "共通の友達 #{mutual.size}人"
      end
      if recent_ids.include?(user.id)
        score += 1
        reasons << "最近日記を投稿"
      end
      Result.new(user, score, reasons)
    end.sort_by { |r| [-r.score, -r.user.id] }.first(limit)
  end

  private

  # 自分・すでに友達の人・プロフィール未作成の人は除く
  def candidates
    @candidates ||= User.joins(:profile)
                        .where.not(id: [@viewer.id] + @viewer.friend_ids)
                        .includes(profile: %i[sports_tags genre_generation_tags])
                        .to_a
  end

  def friends_of_candidates
    ids = candidates.map(&:id)
    map = Hash.new { |h, k| h[k] = [] }
    Friendship.accepted.where(requester_id: ids).or(Friendship.accepted.where(addressee_id: ids))
              .pluck(:requester_id, :addressee_id).each do |a, b|
      map[a] << b
      map[b] << a
    end
    map
  end

  def profile_keys(user)
    p = user.profile
    return { sports: [], genres: [], area: nil } unless p

    {
      sports: p.sports_tags.map { |t| t.name.to_s.strip }.compact_blank,
      genres: p.genre_generation_tags.map { |t| t.name.to_s.strip }.compact_blank,
      area: p.location.to_s[PREF_PATTERN, 1] || p.location.to_s.strip.presence
    }
  end
end
