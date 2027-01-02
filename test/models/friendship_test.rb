require "test_helper"

class FriendshipTest < ActiveSupport::TestCase
  setup do
    @a = create_user
    @b = create_user
  end

  test "自分には申請できない" do
    assert_not Friendship.new(requester: @a, addressee: @a).valid?
  end

  test "同じ2人の間で逆向きの申請は重ねてできない" do
    Friendship.create!(requester: @a, addressee: @b)
    assert_not Friendship.new(requester: @b, addressee: @a).valid?
  end

  test "申請すると相手に通知が届く" do
    assert_difference -> { Notification.where(visited_id: @b.id).count }, 1 do
      Friendship.create!(requester: @a, addressee: @b)
    end
  end

  test "承認すると友達になる" do
    friendship = Friendship.create!(requester: @a, addressee: @b)
    assert_not @a.friend_with?(@b)
    friendship.accepted!
    assert User.find(@a.id).friend_with?(@b)
    assert User.find(@b.id).friend_with?(@a)
  end
end
