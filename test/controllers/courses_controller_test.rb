require "test_helper"

class CoursesControllerTest < ActionDispatch::IntegrationTest
  test "lists courses" do
    get courses_url
    assert_response :success
  end

  test "shows a course" do
    course = courses(:one)
    get course_url(course)
    assert_response :success
  end
end
