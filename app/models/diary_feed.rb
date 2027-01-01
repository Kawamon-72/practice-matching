# 日記とリポストを新しい順に混ぜた一覧を作る（下までスクロールすると続きを読み込む）
class DiaryFeed
  Item = Struct.new(:diary, :reposted_by, :at)
  Page = Struct.new(:items, :next_cursor)

  PER_PAGE = 10
  PRELOAD = [:diary_likes, :reposts, { media_attachments: :blob }, { user: :profile }, { team: { image_attachment: :blob } }].freeze

  # cursor: この時刻より前のものを読み込む（マイクロ秒の整数）
  def initialize(viewer, cursor: nil)
    @viewer = viewer
    @before = cursor.present? ? Time.zone.at(cursor.to_i / 1_000_000r) : nil
  end

  # みんなの日記
  def everyone
    diaries = older(Diary.visible_to(@viewer)).includes(*PRELOAD).order(created_at: :desc).limit(PER_PAGE + 1)
    reposts = older(Repost.all).includes(user: :profile, diary: PRELOAD).order(created_at: :desc).limit((PER_PAGE + 1) * 2)
    paginate(merge(diaries, reposts))
  end

  # ある人のページ（その人の日記＋その人のリポスト）
  def of(user)
    diaries = older(user.diaries).includes(*PRELOAD).order(created_at: :desc).limit((PER_PAGE + 1) * 2)
                                 .select { |d| d.viewable_by?(@viewer) }
    reposts = older(user.reposts).includes(user: :profile, diary: PRELOAD).order(created_at: :desc).limit(PER_PAGE + 1)
    paginate(merge(diaries, reposts))
  end

  # チームの活動の投稿（メンバーは非公開分も、それ以外は公開分だけ）
  def team_posts(team)
    scope = team.member?(@viewer) ? team.posts : team.posts.published
    posts = older(scope).includes(*PRELOAD, :team).order(created_at: :desc).limit(PER_PAGE + 1).to_a
    paginate(posts.map { |d| Item.new(d, nil, d.created_at) })
  end

  # 自分の日記（公開・非公開すべて）
  def mine
    diaries = older(@viewer.diaries).includes(*PRELOAD).order(created_at: :desc).limit(PER_PAGE + 1).to_a
    items = diaries.map { |d| Item.new(d, nil, d.created_at) }
    paginate(items)
  end

  private

  def older(scope)
    @before ? scope.where(created_at: ...@before) : scope
  end

  def merge(diaries, reposts)
    items = diaries.map { |d| Item.new(d, nil, d.created_at) }
    reposts.each do |r|
      next unless reposter_visible?(r.user) && r.diary.viewable_by?(@viewer)

      items << Item.new(r.diary, r.user, r.created_at)
    end
    items.sort_by { |i| -i.at.to_f }
  end

  def paginate(items)
    page = items.first(PER_PAGE)
    more = items.size > PER_PAGE
    Page.new(page, more ? (page.last.at.to_r * 1_000_000).to_i : nil)
  end

  # 鍵アカウントの人のリポストは、本人と友達にだけ見せる
  def reposter_visible?(user)
    !user.locked? || user.id == @viewer.id || @viewer.friend_with?(user)
  end
end
