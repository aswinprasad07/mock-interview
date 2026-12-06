
from django.contrib import admin
from django.urls import path

from myapp import views

urlpatterns = [
    path('admin_changepassword',views.change_password_get),
    path('change_password_post',views.change_password_post),
    path('admin_complaint',views.complaint_get),
    path('admin_verifycompany',views.verify_company_get),
    path('accept_company/<id>',views.accept_company),
    path('reject_company/<id>',views.reject_company),
    path('admin_reply_post/', views.ReplyComplaint, name='admin_reply_post'),
    path('CompanyReplyComplaint/', views.CompanyReplyComplaint, name='CompanyReplyComplaint'),
    path('admin_viewcompanyreviewandrating',views.view_company_review_and_rating_get),
    path('admin_viewfeedback',views.view_feedback_get),
    path('admin_viewusers',views.view_users_get),
    path('admin_adminhome',views.admin_home_get),


    #####################3
    path('company_addquestions',views.add_questions_get),
    path('company_register_post/',views.company_register_post),
    path('company_addtest',views.add_test_get),
    path('company_addvacancies',views.add_vacancies_get),
    path('company_companychangepassword',views.company_change_password_get),
    path('company_companyhome',views.company_home_get),
    path('company_createinterview',views.create_interview_get),
    path('company_editinterview',views.edit_interview_get),
    path('company_editprofile',views.edit_profile_get),
    path('company_editquestions',views.edit_questions_get),
    path('company_edittest',views.edit_test_get),
    path('company_editvacancy',views.edit_vacancy_get),
    path('company_register',views.company_register_get),
    path('user_forgotpass',views.user_forgotpass),
    path('user_Forgot_password',views.user_Forgot_password),
    path('company_viewapplications',views.view_applications_get),
    path('company_viewcandidate',views.view_candidate_get),
    path('company_viewcreateinterview',views.view_create_interview_get),
    path('company_viewownreview',views.view_own_review_get),
    path('company_viewcompanyprofile',views.view_company_profile_get),
    path('company_viewquestions',views.view_questions_get),
    path('view_vacancy_get/',views.view_vacancy_get),

    path('update_profile_get',views.update_profile_get),
    path('AddVacancy/',views.AddVacancy),
    path('EditVacancy/<id>/',views.EditVacancy),
    path('DeleteVacancy/<id>/',views.DeleteVacancy),
    path('view_test_get/<id>/',views.view_test_get),
    path('AddTest/',views.AddTest),
    path('EditTest/<id>/',views.EditTest),
    path('DeleteTest/<id>/',views.DeleteTest),
    path('manage_questions/<id>/',views.manage_questions),
    path('AddTestQuestions/',views.AddTestQuestions),
    path('EditTestQuestions/<id>/',views.EditTestQuestions),
    path('DeleteQuestion/<id>/',views.DeleteQuestion),
    path('ViewInterviewQuestions/<id>/',views.ViewInterviewQuestions),
    path('AddInterViewQuestion/',views.AddInterViewQuestion),
    path('EditInterViewQuestion/<id>/',views.EditInterViewQuestion),
    path('DeleteInterviewQuestion/<id>/',views.DeleteInterviewQuestion),
    path('AcceptCandidate/<id>/',views.AcceptCandidate),
    path('RejectCandidate/<id>/',views.RejectCandidate),
    path('ChangePassword/',views.ChangePassword),
    path('CompanyViewUserTestMark/', views.CompanyViewUserTestMark),
    path('ScheduleInterview/', views.ScheduleInterview),
    path('ScheduleInterviewPost/', views.ScheduleInterviewPost),
    path('ShortlistCandidate/<cid>/<vid>/', views.ShortlistCandidate),
    path('DeleteFromShortlist/<id>/', views.DeleteFromShortlist),
    path('ViewShortList/', views.ViewShortList),
    path('ViewInterviewSchedule/', views.ViewInterviewSchedule),
    path('removeCandidate/<id>', views.removeCandidate),

    #################

    path('login',views.login_get),
    path('login_post',views.login_post),
    path('FlutterLogin/',views.FlutterLogin),
    path('UserRegistration/',views.UserRegistration),


    path('ViewUserProfile/',views.ViewUserProfile),
    path('UserUpdateProfile/',views.UserUpdateProfile),
    path('Viewvacancy/',views.Viewvacancy),
    path('ApplyVacancy/',views.ApplyVacancy),
    path('Viewcompany/',views.Viewcompany),
    path('Reviews/',views.Reviews),
    path('SendCompanyReview/',views.SendCompanyReview),
    path('ComplaintAgainstCompany/',views.ComplaintAgainstCompany),
    path('Complaints/',views.Complaints),
    path('Feedback/',views.Feedback),
    path('SendFeedback/',views.SendFeedback),
    path('UserViewApplicationStatus/',views.UserViewApplicationStatus),
    path('UserChangePassword/',views.UserChangePassword),
    path('UserViewTest/',views.UserViewTest),
    path('UserViewQuestions/',views.UserViewQuestions),
    path('UserTestMarkPost/',views.UserTestMarkPost),
    path('userviewquestion/',views.userviewquestion),
    path('addanswer/',views.addanswer),
    path('company_complaint_get/',views.company_complaint_get),
    path('MyMockValuation/',views.MyMockValuation),

    path('chat/<id>/', views.chat),
    path('chat_view/', views.chat_view),
    path('chat_send/<msg>/', views.chat_send),
    path('User_sendchat/', views.User_sendchat),
    path('User_viewchat/', views.User_viewchat),
    path('resume_predict_api/', views.resume_predict_api),
    path('user_Forgot_app/', views.user_Forgot_app),
    path('admin_user_activity/<id>/', views.admin_user_activity),



















]
