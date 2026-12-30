require 'test_helper'

class UserTest < ActiveSupport::TestCase
  test 'should require a valid email address' do
    user = FactoryBot.build(:user, email_address: 'invalid')

    assert_not user.valid?
    assert user.errors.of_kind?(:email_address, :invalid)
  end

  test 'should require a password on creation' do
    user = FactoryBot.build(:user, password: nil)

    assert_not user.valid?
    assert user.errors.of_kind?(:password, :blank)
  end

  test 'should require a confirmed password of at least 8 characters on creation' do
    user = FactoryBot.build(:user)

    assert_matches validate_length_of(:password).is_at_least(8), user
    assert_matches validate_confirmation_of(:password), user
    assert_matches validate_presence_of(:password_confirmation), user
  end

  test 'should require a confirmed password of at least 8 characters when it changes' do
    user = FactoryBot.create(:user)

    assert_matches validate_length_of(:password).is_at_least(8), user
    assert_matches validate_confirmation_of(:password), user
    assert_matches validate_presence_of(:password_confirmation), user
  end

  test 'should not require the password when another attribute changes' do
    # Loaded again, as the created user still holds its password.
    user = User.find(FactoryBot.create(:user).id)

    user.email_address = 'new@example.com'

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
