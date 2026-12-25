require 'test_helper'

class UserTest < ActiveSupport::TestCase
  test 'is valid with a compliant password and confirmation' do
    user = User.new(
      email_address: 'john@example.com',
      password: 'password123',
      password_confirmation: 'password123'
    )

    assert_predicate user, :valid?
  end

  test 'requires password on creation' do
    user = User.new(email_address: 'john@example.com')

    assert_not user.valid?
    assert_includes user.errors[:password], "can't be blank"
  end

  test 'requires password to be at least 8 characters' do
    user = User.new(
      email_address: 'john@example.com',
      password: 'short',
      password_confirmation: 'short'
    )

    assert_not user.valid?
    assert_includes user.errors[:password], 'is too short (minimum is 8 characters)'
  end

  test 'requires password confirmation' do
    user = User.new(
      email_address: 'john@example.com',
      password: 'password123',
      password_confirmation: nil
    )

    assert_not user.valid?
    assert_includes user.errors[:password_confirmation], "can't be blank"
  end

  test 'requires matching password confirmation' do
    user = User.new(
      email_address: 'john@example.com',
      password: 'password123',
      password_confirmation: 'different123'
    )

    assert_not user.valid?
    assert_includes user.errors[:password_confirmation], "doesn't match Password"
  end

  test 'does not require password when updating unrelated attributes' do
    user = FactoryBot.create(:user)

    user.email_address = 'new@example.com'

    assert_predicate user, :valid?
  end

  test 'requires confirmation when changing password' do
    user = FactoryBot.create(:user)

    user.password = 'newpassword123'
    user.password_confirmation = nil

    assert_not user.valid?
    assert_includes user.errors[:password_confirmation], "can't be blank"
  end

  test 'requires minimum length when changing password' do
    user = FactoryBot.create(:user)

    user.password = 'short'
    user.password_confirmation = 'short'

    assert_not user.valid?
    assert_includes user.errors[:password], 'is too short (minimum is 8 characters)'
  end

  test 'accepts valid password change' do
    user = FactoryBot.create(:user)

    user.password = 'newpassword123'
    user.password_confirmation = 'newpassword123'

    assert_predicate user, :valid?
  end

  test 'should require the current password as challenge when given' do
    user = FactoryBot.create(:user, password: 'password')

    assert_matches allow_values(nil, 'password').for(:password_challenge), user
    assert_not_matches allow_values('', 'wrong password').for(:password_challenge), user
  end

  test 'should destroy its sessions when disabled' do
    user = user_with_sessions

    assert_difference -> { user.sessions.count }, -2 do
      user.update!(enabled: false)
    end
  end

  test 'should destroy its other sessions only when the password changes' do
    user = user_with_sessions
    other_session = user.sessions.excluding(Current.session).sole

    user.update!(password: 'new password', password_confirmation: 'new password')

    assert_equal [Current.session], user.sessions.reload
    assert_not Session.exists?(other_session.id)
  end

  test 'should destroy all its sessions when the password changes without a current session' do
    user = user_with_sessions
    Current.session = nil

    assert_difference -> { user.sessions.count }, -2 do
      user.update!(password: 'new password', password_confirmation: 'new password')
    end
  end

  test 'should keep its sessions when another attribute changes' do
    user = user_with_sessions

    assert_no_difference -> { user.sessions.count } do
      user.update!(email_address: 'new@example.com')
    end
  end

  private

  # @return [User] a user with two sessions, signed in with the first one
  def user_with_sessions
    FactoryBot.create(:user).tap do |user|
      2.times { user.sessions.create! }
      Current.session = user.sessions.first
    end
  end
end
