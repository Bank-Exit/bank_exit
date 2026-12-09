require 'test_helper'

class SessionTest < ActiveSupport::TestCase
  setup do
    @user = FactoryBot.create(:user)
  end

  test 'should list only the sessions created during the session duration' do
    recent_session = @user.sessions.create!(created_at: (Session::DURATION - 1.minute).ago)
    @user.sessions.create!(created_at: (Session::DURATION + 1.minute).ago)

    assert_equal [recent_session], Session.active
  end

  test 'should resume a session from its id' do
    session = @user.sessions.create!

    assert_equal session, Session.resume(session.id)
  end

  test 'should resume no session without id' do
    assert_nil Session.resume(nil)
  end

  test 'should not resume an expired session' do
    session = @user.sessions.create!(created_at: (Session::DURATION + 1.minute).ago)

    assert_nil Session.resume(session.id)
  end

  test 'should not resume the session of a disabled user' do
    session = @user.sessions.create!
    @user.update_column(:enabled, false)

    assert_nil Session.resume(session.id)
  end
end
