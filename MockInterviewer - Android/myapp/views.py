import smtplib
from datetime import datetime
from email.mime.multipart import MIMEMultipart
from email.mime.text import MIMEText

from django.contrib import messages
from django.contrib.auth import authenticate, logout, login
from django.contrib.auth.hashers import check_password, make_password
from django.core.files.storage.filesystem import FileSystemStorage
from django.http import JsonResponse
from django.shortcuts import render, redirect, get_object_or_404
from django.contrib.auth.models import User,Group
from django.contrib.auth.decorators import login_required

# Create your views here.
from myapp.models import *


def login_get(request):
    logout(request)
    return render(request,'LOGIN.html')

def login_post(request):
    username = request.POST['username']
    password = request.POST['password']
    user=authenticate(username=username,password=password)
    if user is not None:
        if user.groups.filter(name="Admin").exists():
            login(request,user)
            return redirect('/myapp/admin_adminhome')
        elif user.groups.filter(name="Company").exists():
            k=CompanyTable.objects.get(LOGIN__id=user.id)
            if k.status == 'Company':
                login(request, user)
                return redirect('/myapp/company_companyhome')
            else:
                messages.error(request, "Admin not Verified!")
                return redirect('/myapp/login')
        else:
            messages.error(request,"Username or Password is incorrect!")
            return redirect('/myapp/login')
    else:
        messages.error(request, "Username or Password is incorrect!")

        return redirect('/myapp/login')


def admin_home_get(request):
    return render(request,'Admin/ADMIN HOME.html')

def change_password_get(request):
    return render(request,'Admin/CHANGE PASSWORD.html')

def change_password_post(request):
    oldpassword = request.POST['textfield']
    newpassword = request.POST['textfield2']
    confirmpassword = request.POST['textfield3']

    if newpassword==confirmpassword:
        f = check_password(oldpassword,request.user.password)
        if f:
            user = request.user
            user.set_password(newpassword)
            user.save()

            logout(request)

            messages.success(request,'Password changed successfully')
            return redirect('/myapp/login')
        else:
            messages.success(request,'Invalid Current Password!!.')
            return redirect('/myapp/admin_changepassword')
    else:
        logout(request)
        messages.success(request, 'New and Current Password Doesnt Match!!')
        return redirect('/myapp/admin_changepassword')


@login_required(login_url='/myapp/login')
def complaint_get(request):
    v= ComplaintTable.objects.all()
    return render(request,'Admin/COMPLAINT.html',{"data":v})


@login_required(login_url='/myapp/login')
def company_complaint_get(request):
    v= ComplaintTable.objects.filter(COMPANY__LOGIN__id=request.user.id)
    return render(request,'Company/COMPLAINT.html',{"data":v})

@login_required(login_url='/myapp/login')
def ReplyComplaint(request):
    if request.method == 'POST':
        complaint_id = request.POST.get('id')
        reply_text = request.POST.get('reply')
        ob = ComplaintTable.objects.get(id=complaint_id)
        ob.reply = reply_text
        ob.status='Replied By Admin'
        ob.save()
        return redirect('/myapp/admin_complaint')
@login_required(login_url='/myapp/login')
def CompanyReplyComplaint(request):
    if request.method == 'POST':
        complaint_id = request.POST.get('id')
        reply_text = request.POST.get('reply')
        ob = ComplaintTable.objects.get(id=complaint_id)
        ob.reply = reply_text
        ob.status='Replied By Company'
        ob.save()
        return redirect('/myapp/company_complaint_get')
@login_required(login_url='/myapp/login')
def verify_company_get(request):
    v=CompanyTable.objects.all()
    return render(request,'Admin/VERIFY COMPANY.html',{"data":v})
@login_required(login_url='/myapp/login')
def accept_company(request,id):
    v = CompanyTable.objects.get(id=id)
    v.status='Company'
    v.save()
    return redirect('/myapp/admin_verifycompany')


def reject_company(request,id):
    v = CompanyTable.objects.get(id=id)
    v.status='rejected'
    v.save()


    return redirect('/myapp/admin_verifycompany')
@login_required(login_url='/myapp/login')
def view_company_review_and_rating_get(request):
    v = ReviewTable.objects.all()
    return render(request,'Admin/VIEW COMPANY REVIEW AND RATING.html',{"data":v})
@login_required(login_url='/myapp/login')
def view_feedback_get(request):
    v=FeedbackTable.objects.all()
    return render(request,'Admin/VIEW FEEDBACKKK.html',{"data":v})
@login_required(login_url='/myapp/login')
def view_users_get(request):
    v = UserTable.objects.all()
    return render(request, 'Admin/VIEW USERS.html',{"data":v})



##################################


def company_register_get(request):
    return render(request, 'Company/COMPANY REGISTER.html')

def company_register_post(request):
    company_name=request.POST['companyname']
    company_email=request.POST['email']
    company_phone=request.POST['companyphone']
    company_estdate=request.POST['companyestdate']
    company_type=request.POST['companytype']
    company_post=request.POST['companypost']
    company_pincode=request.POST['companypincode']
    company_district=request.POST['companydistrict']
    company_state=request.POST['companystate']
    company_website=request.POST['companywebsite']
    company_logo=request.FILES['companylogo']
    company_proof=request.FILES['companyproof']
    company_username=request.POST['companyusername']
    company_password=request.POST['companypassword']
    ob=CompanyTable()
    ob.name=company_name
    ob.email=company_email
    ob.est_date=company_estdate
    ob.type=company_type
    ob.logo=company_logo
    ob.post=company_post
    ob.pin=company_pincode
    ob.website=company_website
    ob.state=company_state
    ob.phone=company_phone
    ob.proof=company_proof
    ob.district=company_district
    ob.status='pending'
    user=User.objects.create(username=company_username,password=make_password(company_password))
    user.save()
    user.groups.add(Group.objects.get(name='Company'))
    ob.LOGIN=user
    ob.save()
    return redirect('/myapp/login')





@login_required(login_url='/myapp/login')
def add_questions_get(request):
    return render(request,'Company/ADD QUESTIONS.html')
@login_required(login_url='/myapp/login')
def add_test_get(request):
    return render(request,'Company/ADD TEST.html')
@login_required(login_url='/myapp/login')
def add_vacancies_get(request):
    return render(request,'Company/ADD VACANCIES.html')
@login_required(login_url='/myapp/login')
def company_change_password_get(request):
    return render(request,'Company/CHANGE PASSWORD.html')
@login_required(login_url='/myapp/login')
def company_home_get(request):
    return render(request,'Company/COMPANY HOME.html')
@login_required(login_url='/myapp/login')
def create_interview_get(request):
    return render(request,'Company/CREATE INTERVIEW.html')
@login_required(login_url='/myapp/login')
def edit_interview_get(request):
    return render(request,'Company/EDIT INTERVIEW.html')


@login_required(login_url='/myapp/login')
def edit_questions_get(request):
    return render(request,'Company/EDIT QUESTIONS.html')
@login_required(login_url='/myapp/login')
def edit_test_get(request):
    return render(request,'Company/EDIT TEST.html')
@login_required(login_url='/myapp/login')
def edit_vacancy_get(request):
    return render(request,'Company/EDIT VACANCY.html')

@login_required(login_url='/myapp/login')
def view_applications_get(request):
    ob=CandidateTable.objects.filter(VACCANCY__COMPANY__LOGIN__id=request.user.id)
    return render(request,'Company/VIEW APPLICATIONS.html',{'data':ob})
@login_required(login_url='/myapp/login')
def view_candidate_get(request):
    return render(request,'Company/VIEW CANDIDATE.html')
@login_required(login_url='/myapp/login')
def view_create_interview_get(request):
    return render(request,'Company/VIEW CREATE INTERVIEW.html')
@login_required(login_url='/myapp/login')
def view_own_review_get(request):
    ob=ReviewTable.objects.filter(COMPANY__LOGIN__id=request.user.id)
    return render(request,'Company/VIEW OWN REVIEW.html',{'data':ob})
@login_required(login_url='/myapp/login')
def view_company_profile_get(request):
    print(request.user.id,"kkkkkkkkkkkkk")
    v = CompanyTable.objects.get(LOGIN__id=request.user.id)
    return render(request,'Company/VIEW PROFILE.html',{"val":v})

@login_required(login_url='/myapp/login')
def edit_profile_get(request):
    v = CompanyTable.objects.get(LOGIN__id=request.user.id)
    return render(request, 'Company/EDIT PROFILE.html',{"data":v,"est_date":str(v.est_date)})
@login_required(login_url='/myapp/login')
def update_profile_get(request):
    company_name = request.POST['companyname']
    company_email = request.POST['email']
    company_phone = request.POST['companyphone']
    company_estdate = request.POST['companyestdate']
    company_type = request.POST['companytype']
    company_post = request.POST['companypost']
    company_pincode = request.POST['companypincode']
    company_district = request.POST['companydistrict']
    company_state = request.POST['companystate']
    company_website = request.POST['companywebsite']
    ob = CompanyTable.objects.get(LOGIN__id=request.user.id)
    if 'companylogo' in request.FILES:
        company_logo = request.FILES['companylogo']
        ob.logo = company_logo
        ob.save()


    if 'companyproof' in request.FILES:
        company_proof = request.FILES['companyproof']
        ob.proof=company_proof
        ob.save()

    ob.name = company_name
    ob.email = company_email
    ob.est_date = company_estdate
    ob.type = company_type
    ob.post = company_post
    ob.pin = company_pincode
    ob.website = company_website
    ob.state = company_state
    ob.phone = company_phone
    ob.district = company_district
    ob.save()
    return redirect('/myapp/company_viewcompanyprofile')
@login_required(login_url='/myapp/login')
def view_questions_get(request):
    return render(request,'Company/VIEW QUESTIONS.html')

@login_required(login_url='/myapp/login')
def view_vacancy_get(request):
    ob=VaccancyTable.objects.filter(COMPANY__LOGIN__id=request.user.id)
    return render(request,'Company/VIEW VACANCY.html',{'data':ob,"d":datetime.now().date()})
@login_required(login_url='/myapp/login')
def AddVacancy(request):
    position=request.POST['position']
    no_of_vaccancy=request.POST['no_of_vaccancy']
    start=request.POST['start_date']
    end=request.POST['end_date']
    ob=VaccancyTable()
    ob.position=position
    ob.no_of_vaccancy=no_of_vaccancy
    ob.start=start
    ob.end=end
    ob.COMPANY=CompanyTable.objects.get(LOGIN__id=request.user.id)
    ob.save()
    return redirect('/myapp/view_vacancy_get/')

@login_required(login_url='/myapp/login')
def EditVacancy(request,id):
    position = request.POST['position']
    no_of_vaccancy = request.POST['no_of_vaccancy']
    start = request.POST['start_date']
    end = request.POST['end_date']
    ob = VaccancyTable.objects.get(id=id)
    ob.position = position
    ob.no_of_vaccancy = no_of_vaccancy
    ob.start = start
    ob.end = end
    ob.COMPANY = CompanyTable.objects.get(LOGIN__id=request.user.id)
    ob.save()
    return redirect('/myapp/view_vacancy_get/')
@login_required(login_url='/myapp/login')
def DeleteVacancy(request,id):
    VaccancyTable.objects.get(id=id).delete()
    return redirect('/myapp/view_vacancy_get/')



@login_required(login_url='/myapp/login')
def view_test_get(request,id):
    ob=TestTable.objects.filter(VACCANCY__id=id).first()
    request.session['vaccancy_id']=id
    return render(request,'Company/VIEW TEST.html',{'data':ob})

@login_required(login_url='/myapp/login')
def AddTest(request):
    vid=request.session['vaccancy_id']
    test_name=request.POST['test_name']
    test_type=request.POST['test_type']
    start=request.POST['start_time']
    end=request.POST['end_time']
    date=request.POST['test_date']
    ob=TestTable()
    ob.test_name=test_name
    ob.test_type=test_type
    ob.start=start
    ob.end=end
    ob.date=date
    ob.status='active'
    ob.VACCANCY=VaccancyTable.objects.get(id=vid)
    ob.save()
    return redirect(f'/myapp/view_test_get/{vid}/')

@login_required(login_url='/myapp/login')
def EditTest(request,id):
    vid=request.session['vaccancy_id']
    test_name=request.POST['test_name']
    test_type=request.POST['test_type']
    start=request.POST['start_time']
    end=request.POST['end_time']
    date=request.POST['test_date']
    ob=TestTable.objects.get(id=id)
    ob.test_name=test_name
    ob.test_type=test_type
    ob.start=start
    ob.end=end
    ob.date=date
    ob.status='active'
    ob.VACCANCY=VaccancyTable.objects.get(id=vid)
    ob.save()
    return redirect(f'/myapp/view_test_get/{vid}/')

@login_required(login_url='/myapp/login')
def DeleteTest(request,id):
    vid=request.session['vaccancy_id']
    TestTable.objects.get(id=id).delete()
    return redirect(f'/myapp/view_test_get/{vid}/')
@login_required(login_url='/myapp/login')
def manage_questions(request,id):
    ob=QuestionTable.objects.filter(TEST__id=id)
    request.session['test_id']=id
    return render(request,'Company/VIEW QUESTIONS.html',{'data':ob})
@login_required(login_url='/myapp/login')
def AddTestQuestions(request):
    tid=request.session['test_id']
    question=request.POST['question']
    option1=request.POST['option1']
    option2=request.POST['option2']
    option3=request.POST['option3']
    option4=request.POST['option4']
    answer=request.POST['answer']
    ob=QuestionTable()
    ob.question=question
    ob.option1=option1
    ob.option2=option2
    ob.option3=option3
    ob.option4=option4
    ob.answer=answer
    ob.TEST=TestTable.objects.get(id=tid)
    ob.save()
    return redirect(f'/myapp/manage_questions/{tid}')

@login_required(login_url='/myapp/login')
def EditTestQuestions(request,id):
    tid=request.session['test_id']
    question=request.POST['question']
    option1=request.POST['option1']
    option2=request.POST['option2']
    option3=request.POST['option3']
    option4=request.POST['option4']
    answer=request.POST['answer']
    ob=QuestionTable.objects.get(id=id)
    ob.question=question
    ob.option1=option1
    ob.option2=option2
    ob.option3=option3
    ob.option4=option4
    ob.answer=answer
    ob.TEST=TestTable.objects.get(id=tid)
    ob.save()
    return redirect(f'/myapp/manage_questions/{tid}')
@login_required(login_url='/myapp/login')
def DeleteQuestion(request,id):
    tid=request.session['test_id']
    QuestionTable.objects.get(id=id).delete()
    return redirect(f'/myapp/manage_questions/{tid}')


@login_required(login_url='/myapp/login')
def ViewInterviewQuestions(request,id):
    ob=InterviewQuestions.objects.filter(VACCANCY__id=id)
    request.session['vaccancy_id']=id
    return render(request,'Company/VIEW CREATE INTERVIEW.html',{'data':ob})
@login_required(login_url='/myapp/login')
def AddInterViewQuestion(request):
    vid=request.session['vaccancy_id']
    question=request.POST['question']
    answer=request.POST['answer']
    ob=InterviewQuestions()
    ob.answer=answer
    ob.question=question
    ob.VACCANCY=VaccancyTable.objects.get(id=vid)
    ob.save()
    return redirect(f'/myapp/ViewInterviewQuestions/{vid}')
@login_required(login_url='/myapp/login')
def EditInterViewQuestion(request,id):
    vid=request.session['vaccancy_id']
    question=request.POST['question']
    answer=request.POST['answer']
    ob=InterviewQuestions.objects.get(id=id)
    ob.answer=answer
    ob.question=question
    ob.save()
    return redirect(f'/myapp/ViewInterviewQuestions/{vid}')
@login_required(login_url='/myapp/login')
def DeleteInterviewQuestion(request,id):
    vid=request.session['vaccancy_id']
    InterviewQuestions.objects.get(id=id).delete()
    return redirect(f'/myapp/ViewInterviewQuestions/{vid}')
@login_required(login_url='/myapp/login')
def AcceptCandidate(request,id):
    ob=CandidateTable.objects.get(id=id)
    ob.status='approved'
    ob.save()
    return redirect('/myapp/company_viewapplications')
@login_required(login_url='/myapp/login')
def RejectCandidate(request,id):
    ob=CandidateTable.objects.get(id=id)
    ob.status='rejected'
    ob.save()
    return redirect('/myapp/company_viewapplications')
@login_required(login_url='/myapp/login')
def ChangePassword(request):
    if request.method=='POST':
        current_password = request.POST['Current Password']
        confirm_password = request.POST['Confirm Password']
        f = check_password(current_password, request.user.password)
        if f:
            user = request.user
            user.set_password(confirm_password)
            user.save()

            logout(request)
            messages.success(request, 'password changes successfully.')
            return redirect('/myapp/ChangePassword/')
        else:
            messages.warning(request, 'Invalid Current Password.')
            return redirect('/myapp/ChangePassword/')

    return render(request,'Company/CHANGE PASSWORD.html')

from django.db.models import Sum, IntegerField
from django.db.models.functions import Cast
@login_required(login_url='/myapp/login')
def CompanyViewUserTestMark(request):
    company = CompanyTable.objects.get(LOGIN=request.user)
    # Fetch vacancies posted by the company
    vacancies = VaccancyTable.objects.filter(COMPANY=company)
    # Prepare data for template: vacancies with tests, candidate users, and marks
    vacancy_data = []
    for vacancy in vacancies:
        tests = TestTable.objects.filter(VACCANCY=vacancy)
        test_data = []
        for test in tests:
            # Find candidate users for this vacancy who have marks for this test
            candidates = CandidateTable.objects.filter(VACCANCY=vacancy,USER__marktable__QUESTION__TEST=test).distinct()
            user_marks = []
            for candidate in candidates:
                user = candidate.USER
                # Calculate total mark for the user for this test
                total_mark = MarkTable.objects.filter(USER=user,QUESTION__TEST=test).aggregate(total=Sum(Cast('mark', IntegerField())))['total'] or 0
                total_mock_mark = MockInterviewTable.objects.filter(CANDIDATE=CandidateTable.objects.filter(USER=user,VACCANCY=vacancy).first(),InterviewQuestions__VACCANCY=vacancy).aggregate(total=Sum(Cast('mark', IntegerField())))['total'] or 0
                obint=InterviewTable.objects.filter(VACCANCY=vacancy,CANDIDATE=candidate)
                s=0
                if len(obint)>0:
                    s=1
                user_marks.append({'user': user,'total_mark': total_mark+total_mock_mark,'candidate': candidate,"s":s})
            test_data.append({'test': test,'users': user_marks,})
        vacancy_data.append({'vacancy': vacancy,'tests': test_data,})
    context = {'vacancy_data': vacancy_data,}
    return render(request, 'company/view_shortlist.html', context)
@login_required(login_url='/myapp/login')
def ShortlistCandidate(request,cid,vid):
    ob=InterviewTable()
    ob.CANDIDATE=CandidateTable.objects.get(USER__id=cid,VACCANCY__id=vid)
    ob.VACCANCY_id=vid
    ob.time = datetime.now()
    ob.date=datetime.today()
    ob.save()
    return redirect('/myapp/ScheduleInterview/')
@login_required(login_url='/myapp/login')
def ScheduleInterview(request):
    ob=InterviewTable.objects.all()
    return render(request,'company/schedule_interview.html',{'data':ob})


from django.http import JsonResponse

@login_required(login_url='/myapp/login')
def ScheduleInterviewPost(request):
    link = request.POST['link']
    type = request.POST['type']
    date = request.POST['date']
    time = request.POST['time']

    # Update the record
    ob = InterviewTable.objects.get(id=request.POST['id'])
    ob.link = link
    ob.type = type
    ob.date = date
    ob.time = time
    ob.save()

    # Return JSON instead of redirecting
    return JsonResponse({'status': 'success', 'message': 'Interview Scheduled Successfully'})
@login_required(login_url='/myapp/login')
def DeleteFromShortlist(request,id):
    InterviewTable.objects.get(id=id).delete()
    return redirect('/myapp/ScheduleInterview/')
@login_required(login_url='/myapp/login')
def removeCandidate(request,id):
    CandidateTable.objects.get(id=id).delete()
    return redirect('/myapp/CompanyViewUserTestMark/')


##################################################

def FlutterLogin(request):
    username=request.POST['username']
    password=request.POST['password']
    user=authenticate(username=username,password=password)
    if user is not None:
        if user.groups.filter(name='user').exists():
            return JsonResponse({'status':'ok','lid':user.id})
        else:
            return JsonResponse({'status':'fail'})
    else:
        return JsonResponse({'status': 'fail'})



def UserRegistration(request):
    name=request.POST['name']
    email=request.POST['email']
    dob=request.POST['dob']
    gender=request.POST['gender']
    photo=request.FILES['photo']
    resume=request.FILES['resume']
    place=request.POST['place']
    post=request.POST['post']
    pin=request.POST['pin']
    state=request.POST['state']
    phone=request.POST['phone']
    city=request.POST['city']
    username=request.POST['username']
    password=request.POST['password']
    if User.objects.filter(username=username).exists():
        return JsonResponse({'status':'exists'})
    user = User.objects.create(username=username, password=make_password(password))
    user.save()

    user.groups.add(Group.objects.get(name='user'))
    ob=UserTable()
    ob.LOGIN = user
    ob.name=name
    ob.city=city
    ob.state=state
    ob.phone=phone
    ob.resume=resume
    ob.pin=pin
    ob.post=post
    ob.email=email
    ob.place=place
    ob.dob=dob
    ob.gender=gender
    ob.photo=photo
    ob.save()
    return JsonResponse({'status':'ok'})


def Viewvacancy(request):
    lid = request.POST.get('lid')
    user = None
    if lid:
        user = UserTable.objects.get(LOGIN__id=lid)

    ob = VaccancyTable.objects.filter(COMPANY__status='Company').order_by('-id')
    mdata = []

    for i in ob:

        is_applied = False
        if user:
            is_applied = CandidateTable.objects.filter(USER=user, VACCANCY=i).exists()

        data = {
            'id': i.id,
            'position': i.position,
            'no_of_vaccancy': i.no_of_vaccancy,
            'start': i.start.strftime("%d %b %Y"),
            'end': i.end.strftime("%d %b %Y"),
            'COMPANY': i.COMPANY.name,
            'COMPANY_id': i.COMPANY.id,
            'COMPANY_LOGO': i.COMPANY.logo.url,
            'applied': is_applied
        }
        mdata.append(data)

    return JsonResponse({'status': 'ok', 'data': mdata})

def ApplyVacancy(request):
    lid=request.POST['lid']
    vid=request.POST['vid']
    ob=CandidateTable()
    ob.USER=UserTable.objects.get(LOGIN__id=lid)
    ob.VACCANCY_id=vid
    ob.date=datetime.today()
    ob.status='pending'
    ob.save()
    return JsonResponse({'status':'ok'})

def Viewcompany(request):
    ob=CompanyTable.objects.filter(status='Company')
    mdata=[]
    for i in ob:
        data={
            'id':i.id,
            'name':i.name,
            'email':i.email,
            'est_date':i.est_date,
            'type':i.type,
            'logo':i.logo.url,
            'post':i.post,
            'pin':str(i.pin),
            'website':i.website,
            'state':i.state,
            'phone':str(i.phone),
            'proof':i.proof.url,
            'district':i.district,
        }
        mdata.append(data)
    return JsonResponse({'status':'ok','data':mdata})


def Reviews(request):
    cid=request.POST['cid']
    ob=ReviewTable.objects.filter(COMPANY__id=cid)
    mdata=[]
    for i in ob:
        data={
            'review':i.review,
            'date':i.date,
            'rating':i.rating,
            'USER':i.USER.name,
            'USER_PHOTO':i.USER.photo.url,
        }
        mdata.append(data)
    return JsonResponse({'status':'ok','data':mdata})

def SendCompanyReview(request):
    lid=request.POST['lid']
    cid=request.POST['cid']
    review=request.POST['review']
    rating=request.POST['rating']
    ob=ReviewTable()
    ob.review=review
    ob.rating=rating
    ob.USER = UserTable.objects.get(LOGIN__id=lid)
    ob.COMPANY_id = cid
    ob.date=datetime.today()
    ob.save()
    return JsonResponse({'status':'ok'})



def ComplaintAgainstCompany(request):
    lid=request.POST['lid']
    cid=request.POST['cid']
    complaint=request.POST['complaint']
    ob=ComplaintTable()
    ob.complaint=complaint
    ob.reply='pending'
    ob.date=datetime.today()
    ob.USER=UserTable.objects.get(LOGIN__id=lid)
    ob.COMPANY_id=cid
    ob.save()
    return JsonResponse({'status':'ok'})



def Complaints(request):
    lid=request.POST['lid']
    ob=ComplaintTable.objects.filter(USER__LOGIN__id=lid)
    mdata=[]
    for i in ob:
        data={
            'complaint':i.complaint,
            'reply':i.reply,
            'date':i.date,
            'COMPANY':i.COMPANY.name,
        }
        mdata.append(data)
    return JsonResponse({'status':'ok','data':mdata})



def Interviews(request):
    ob=InterviewTable.objects.all()
    mdata=[]
    for i in ob:
        data={
            'type':i.type,
            'link':i.link,
            'time':i.time,
            'date':i.date,
            'VACANCY':i.VACCANCY.position,
            'CANDIDATE':i.CANDIDATE.USER.name,
        }
        mdata.append(data)
    return JsonResponse({'status':'ok','data':mdata})


def ViewUserProfile(request):
    lid=request.POST['lid']
    ob= UserTable.objects.get(LOGIN__id=lid)
    data={
        'id':ob.id,
        'name':ob.name,
        'email':ob.email,
        'dob':str(ob.dob)   ,
        'gender':ob.gender,
        'photo':ob.photo.url,
        'place':ob.place,
        'post':ob.post,
        'pin':str(ob.pin),
        'state':ob.state,
        'phone':str(ob.phone),
        'resume':ob.resume.url,
        'city':ob.city,
    }
    return JsonResponse({'status':'ok','data':data})


def UserUpdateProfile(request):
    lid=request.POST['lid']
    name=request.POST['name']
    email=request.POST['email']
    dob=request.POST['dob']
    gender=request.POST['gender']
    place=request.POST['place']
    post=request.POST['post']
    pin=request.POST['pin']
    state=request.POST['state']
    phone=request.POST['phone']
    city=request.POST['city']

    ob=UserTable.objects.get(LOGIN__id=lid)
    ob.name=name
    ob.city=city
    ob.state=state
    ob.phone=phone
    if 'resume' in request.FILES:
        resume = request.FILES['resume']
        ob.resume=resume
    ob.pin=pin
    ob.post=post
    ob.email=email
    ob.place=place
    ob.dob=dob
    ob.gender=gender
    if 'photo' in request.FILES:
        photo = request.FILES['photo']
        ob.photo=photo
    ob.save()
    return JsonResponse({'status':'ok'})


def Feedback(request):
    ob=FeedbackTable.objects.all()
    mdata=[]
    for i in ob:
        data={
            'feedback':i.feedback,
            'date':i.date,
            'USER':i.USER.name,
            'USER_PHOTO':i.USER.photo.url,
        }
        mdata.append(data)
    return JsonResponse({'status':'ok','data':mdata})

def SendFeedback(request):
    lid=request.POST['lid']
    feedback=request.POST['feedback']
    ob=FeedbackTable()
    ob.feedback=feedback
    ob.date=datetime.today()
    ob.USER=UserTable.objects.get(LOGIN__id=lid)
    ob.save()
    return JsonResponse({'status':'ok'})

def UserViewApplicationStatus(request):
    lid=request.POST['lid']
    ob=CandidateTable.objects.filter(USER__LOGIN__id=lid)
    mdata=[]
    for i in ob:
        data={
            'cid':i.id,
            'status':i.status,
            'date':i.date,
            'company_logo':i.VACCANCY.COMPANY.logo.url,
            'company':i.VACCANCY.COMPANY.name,
            'company_id':i.VACCANCY.COMPANY.LOGIN.id,
            'position':i.VACCANCY.position,
            'vid':i.VACCANCY.id,
        }
        mdata.append(data)
    return JsonResponse({'status':'ok','data':mdata})


def UserChangePassword(request):
    lid=request.POST['lid']
    current_password = request.POST['current_password']
    new_password = request.POST['new_password']
    user = User.objects.get(id=lid)
    f = check_password(current_password, user.password)
    if f:
        user = user
        user.set_password(new_password)
        user.save()
        return JsonResponse({'status': 'ok'})
    else:
        return JsonResponse({'status': 'fail'})


def UserViewTest(request):
    vid=request.POST['vid']
    print(vid)
    lid=request.POST['lid']
    print(lid)
    test=TestTable.objects.filter(VACCANCY__id=vid)
    print(test)
    mdata=[]
    for i in test:
        obat=MarkTable.objects.filter(QUESTION__TEST__id=i.id,USER__LOGIN__id=lid)
        status="1"
        if len(obat)>0:
            status="0"
        obdat = MockInterviewTable.objects.filter(InterviewQuestions__VACCANCY__id=i.VACCANCY.id, CANDIDATE__USER__LOGIN__id=lid)
        mstatus = "1"
        if len(obdat) > 0:
            mstatus = "0"
        data={
            'tid':i.id,
            'test_name':i.test_name,
            'test_type':i.test_type,
            'start_time':i.start,
            'end_time':i.end,
            'date':i.date,
            'status':status,
            'mstatus':mstatus,
            'vid':i.VACCANCY.id
        }
        mdata.append(data)
    print(mdata)
    return JsonResponse({'status':'ok','data':mdata})


import random
from django.http import JsonResponse


def UserViewQuestions(request):
    tid = request.POST['tid']

    # order_by('?') shuffles the records, [:10] takes the first 10
    ob = QuestionTable.objects.filter(TEST__id=tid).order_by('?')[:10]

    mdata = []
    for i in ob:
        data = {
            'qid': i.id,
            'tid': i.TEST.id,
            'question': i.question,
            'option1': i.option1,
            'option2': i.option2,
            'option3': i.option3,
            'option4': i.option4,
            'answer': i.answer,
        }
        mdata.append(data)

    return JsonResponse({'status': 'ok', 'data': mdata})

def UserTestMarkPost(request):
    lid = request.POST['lid']
    qid = int(request.POST['qid'])
    user_answer = request.POST['answer']

    question = get_object_or_404(QuestionTable, id=qid)
    correct_answer = question.answer
    mark = "1" if user_answer == correct_answer else "0"
    ob=MarkTable.objects.filter(USER__LOGIN__id=lid,QUESTION = question)
    if len(ob)==0:
        ob = MarkTable()
    else:
        ob=ob[0]
    ob.mark = mark
    ob.answer = user_answer
    ob.USER = UserTable.objects.get(LOGIN__id=lid)
    ob.QUESTION = question
    ob.save()

    return JsonResponse({'status': 'ok', 'mark': mark})

def ViewShortList(request):
    lid=request.POST['lid']
    ob=InterviewTable.objects.filter(CANDIDATE__USER__LOGIN__id=lid)
    mdata=[]
    for i in ob:
        data={
            'sid':i.id,
            'type':i.type,
            'link':i.link,
            'time':i.time,
            'date':i.date,
            'company_logo':i.VACCANCY.COMPANY.logo.url,
            'company':i.VACCANCY.COMPANY.name,
            'position':i.VACCANCY.position,

        }
        mdata.append(data)
    return JsonResponse({'status':'ok','data':mdata})

def ViewInterviewSchedule(request):
    sid=request.POST['sid']
    i = InterviewTable.objects.get(id=sid)
    data = {
        'sid': i.id,
        'type': i.type,
        'link': i.link,
        'time': i.time,
        'date': i.date,
        'company_logo': i.VACCANCY.COMPANY.logo.url,
        'company': i.VACCANCY.COMPANY.name,
        'position': i.VACCANCY.position,

    }
    return JsonResponse({'status': 'ok', 'data': data})




def userviewquestion(request):
    vid=request.POST['vid']
    ob=InterviewQuestions.objects.filter(VACCANCY__id=vid)
    mdata=[]
    for i in ob:
        data={
            'id':i.id,
            'question':i.question,

            'answer':i.answer,
        }
        mdata.append(data)
    return JsonResponse({'status':'ok','data':mdata})


import base64
from PIL import Image
from io import BytesIO
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity
from django.http import JsonResponse

# Import directly from your files
from .headpose import detect_face_direction
from .em import camclick


# Ensure your models are imported correctly
# from .models import MockInterviewTable, CandidateTable

def addanswer(request):
    # 1. Faster Image Handling
    base64_str = request.POST['photo']
    image_data = base64.b64decode(base64_str)

    image_path = r"C:\Users\VICTUS\PycharmProjects\MockInterviewer\output_image.jpg"
    with open(image_path, "wb") as f:
        f.write(image_data)

    # 2. Instant AI Analysis
    # No more subprocess! This calls the function directly in memory.
    head_pose = detect_face_direction(image_path)
    emotion = camclick(image_path)

    print(f"Analysis Results -> Pose: {head_pose}, Emotion: {emotion}")

    # 3. Marks Calculation
    qid = request.POST['qid']
    lid = request.POST['lid']
    vid = request.POST['sid']
    answer = request.POST['answer']
    canswer = request.POST['canswer']

    vectorizer = TfidfVectorizer()
    tfidf_matrix = vectorizer.fit_transform([answer, canswer])
    similarity = cosine_similarity(tfidf_matrix[0:1], tfidf_matrix[1:2])[0][0]

    mark = 10 * similarity
    # Logical check: deduct mark if not looking at screen
    if mark > 1 and head_pose != "Facing Forward":
        mark -= 1

    # 4. Database Save
    ob = MockInterviewTable()
    # Optimization: If you have the lid/vid as foreign keys, use them directly
    try:
        candidate = CandidateTable.objects.get(USER__LOGIN__id=lid, VACCANCY__id=vid)
        ob.CANDIDATE = candidate
        ob.InterviewQuestions_id = qid
        ob.answer = answer
        ob.total_mark = mark
        ob.mark = mark
        ob.action = head_pose
        ob.emotion = emotion
        ob.save()
        return JsonResponse({"status": "ok"})
    except CandidateTable.DoesNotExist:
        return JsonResponse({"status": "error", "message": "Candidate not found"})




########chat###############


def chat(request,id):
    request.session["userid"] = id
    cid = str(request.session["userid"])
    request.session["new"] = cid
    qry = UserTable.objects.get(LOGIN=cid)
    return render(request, "company/CHAT.html", {'photo':qry.photo.url, 'name': qry.name, 'toid': cid})

def chat_view(request):
    fromid = request.user.id
    toid = request.session["userid"]
    qry = UserTable.objects.get(LOGIN=request.session["userid"])
    from django.db.models import Q

    res = ChatTable.objects.filter(Q(sender_id=fromid, receiver_id=toid) | Q(sender_id=toid, receiver_id=fromid)).order_by('id')
    l = []

    for i in res:
        l.append({"id": i.id, "message": i.message, "to": i.receiver_id, "date": i.date, "from": i.sender_id})

    return JsonResponse({'photo': qry.photo.url, "data": l, 'name': qry.name, 'toid': request.session["userid"]})


def chat_send(request, msg):
    lid = request.user.id
    toid = request.session["userid"]
    message = msg

    import datetime
    d = datetime.datetime.now().date()
    chatobt = ChatTable()
    chatobt.message = message
    chatobt.receiver_id = toid
    chatobt.sender_id = lid
    chatobt.date = d
    chatobt.save()

    return JsonResponse({"status": "ok"})


def User_sendchat(request):
    FROM_id=request.POST['from_id']
    TOID_id=request.POST['to_id']
    print((FROM_id,TOID_id))
    msg=request.POST['message']

    from  datetime import datetime
    c=ChatTable()
    c.sender_id=FROM_id
    c.receiver_id=TOID_id
    c.message=msg
    c.date=datetime.now()
    c.save()
    return JsonResponse({'status':"ok"})


def User_viewchat(request):
    fromid = request.POST['from_id']
    toid = request.POST['to_id']
    # lmid = request.POST["lastmsgid"]
    from django.db.models import Q

    res = ChatTable.objects.filter(Q(sender_id=fromid, receiver_id=toid) | Q(sender_id=toid, receiver_id=fromid)).order_by('id')
    l = []

    for i in res:
        l.append({"id": i.id, "msg": i.message, "from": i.sender_id, "date": i.date, "to": i.receiver_id})

    return JsonResponse({"status":"ok",'data':l})



from django.shortcuts import render, get_object_or_404
from .models import (
    UserTable, CandidateTable, ComplaintTable,
    FeedbackTable, MarkTable, InterviewTable,
    MockInterviewTable
)

def admin_user_activity(request, id):
    user = get_object_or_404(UserTable, id=id)

    activities = []

    # 1. Applied for Job
    applications = CandidateTable.objects.filter(USER=user)
    for app in applications:
        activities.append({
            'activity': 'Applied for Job',
            'details': app.VACCANCY.position,
            'date': app.date
        })

    # 2. Complaints
    complaints = ComplaintTable.objects.filter(USER=user)
    for c in complaints:
        activities.append({
            'activity': 'Filed Complaint',
            'details': c.complaint,
            'date': c.date
        })

    # 3. Feedback
    feedbacks = FeedbackTable.objects.filter(USER=user)
    for f in feedbacks:
        activities.append({
            'activity': 'Given Feedback',
            'details': f.feedback,
            'date': f.date
        })

    # 4. Attended Test (only once per test)
    tests = MarkTable.objects.filter(
        USER=user
    ).select_related(
        'QUESTION__TEST'
    ).values(
        'QUESTION__TEST__test_name',
        'QUESTION__TEST__date'
    ).distinct()

    for t in tests:
        activities.append({
            'activity': 'Attended Test',
            'details': t['QUESTION__TEST__test_name'],
            'date': t['QUESTION__TEST__date']
        })

    # 5. Attended Interview
    interviews = InterviewTable.objects.filter(
        CANDIDATE__USER=user
    )

    for i in interviews:
        activities.append({
            'activity': 'Attended Interview',
            'details': i.VACCANCY.position,
            'date': i.date
        })

    # 6. Attended Mock Interview (ONLY ONCE)
    if MockInterviewTable.objects.filter(
        CANDIDATE__USER=user
    ).exists():
        activities.append({
            'activity': 'Attended Mock Interview',
            'details': 'Mock interview completed',
            'date': MockInterviewTable.objects.filter(
                CANDIDATE__USER=user
            ).latest('id').CANDIDATE.date
        })

    # Sort all activities by date (latest first)
    activities = sorted(
        activities,
        key=lambda x: x['date'],
        reverse=True
    )

    return render(request, 'admin/user_activity.html', {
        'user': user,
        'activities': activities
    })

from django.http import JsonResponse
from django.shortcuts import get_object_or_404
from .models import CandidateTable, MockInterviewTable, MarkTable

def MyMockValuation(request):
    if request.method != "POST":
        return JsonResponse({'status': 'error', 'message': 'Invalid request'}, status=400)

    vid = request.POST.get('vid')   # vacancy id
    lid = request.POST.get('lid')
    print(vid,lid)
    print(vid,lid)
    print(vid,lid)
    print(vid,lid)

    candidate = get_object_or_404(CandidateTable, USER__LOGIN__id=lid)

    # ===============================
    # 1️⃣ TEST VALUATION (MCQ)
    # ===============================
    test_marks = MarkTable.objects.filter(
        USER=candidate.USER,
        QUESTION__TEST__VACCANCY__id=vid
    ).select_related('QUESTION')

    test_details = []
    test_score = 0

    for m in test_marks:
        mark = int(m.mark)
        test_score += mark

        test_details.append({
            "question": m.QUESTION.question,
            "user_answer": m.answer,
            "correct_answer": m.QUESTION.answer,
            "mark": mark
        })

    test_total = len(test_details)  # each MCQ = 1 mark

    # ===============================
    # 2️⃣ MOCK INTERVIEW VALUATION
    # ===============================
    mock_answers = MockInterviewTable.objects.filter(
        CANDIDATE=candidate,
        InterviewQuestions__VACCANCY__id=vid
    ).select_related('InterviewQuestions')

    mock_details = []
    mock_score = 0

    for mi in mock_answers:
        mock_score += mi.mark

        mock_details.append({
            "question": mi.InterviewQuestions.question,
            "answer": mi.answer,
            "mark": mi.mark,
            "max_mark": 10,
            "emotion": mi.emotion,
            "action": mi.action
        })

    mock_total = len(mock_details) * 10  # each interview question = 10 marks

    # ===============================
    # 3️⃣ FINAL VALUATION
    # ===============================
    grand_total = test_total + mock_total
    obtained_total = test_score + mock_score

    percentage = (obtained_total / grand_total) * 100 if grand_total > 0 else 0

    if percentage >= 80:
        result = "Excellent"
        decision = "Shortlisted"
        suggestion = "Outstanding performance. Strong technical knowledge and communication skills."
    elif percentage >= 60:
        result = "Good – Can Improve"
        decision = "Wait List"
        suggestion = "Good performance. Improve clarity, confidence, and speed."
    else:
        result = "Needs Improvement"
        decision = "Not Shortlisted"
        suggestion = "Needs more preparation. Focus on basics and interview practice."

    # ===============================
    # 4️⃣ JSON RESPONSE
    # ===============================
    return JsonResponse({
        "status": "success",

        "candidate": {
            "id": candidate.id,
            "name": candidate.USER.name
        },

        "test": {
            "score": test_score,
            "total": test_total,
            "questions": test_details
        },

        "mock_interview": {
            "score": mock_score,
            "total": mock_total,
            "questions": mock_details
        },

        "final_valuation": {
            "obtained": obtained_total,
            "grand_total": grand_total,
            "percentage": round(percentage, 2),
            "result": result,
            "decision": decision,
            "suggestion": suggestion
        }
    })


import PyPDF2

def read_pdf(file_path):
    with open(file_path, 'rb') as file:
        reader = PyPDF2.PdfReader(file)
        num_pages = len(reader.pages)
        txt=""
        for page_number in range(num_pages):
            page = reader.pages[page_number]
            text = page.extract_text()
            txt=txt+text+" "
        return txt

import os
def upres(request):
    res=request.FILES['file']
    fs=FileSystemStorage()
    fn = fs.save(res.name, res)

    txt=read_pdf(os.path.join(r"C:\Users\Aleefa\Desktop\New folder\career_navigator\media",fn))
    print(txt,"=======================================")
    res=predict(txt)
    return JsonResponse({"task":res})
    # return HttpResponse('''<script>alert("Uploaded");window.location='/student_homepage'</script>''')


import os
from django.http import HttpResponse
from django.views.decorators.csrf import csrf_exempt
from django.core.files.storage import default_storage
from .prediction import predict, read_pdf  # Import your existing functions
from .predict1 import predict_fn

@csrf_exempt
def resume_predict_api(request):

    if request.method == 'POST':
        file_obj = request.FILES.get('resume')

        if not file_obj:
            return HttpResponse("No file uploaded", status=400)

        file_name = default_storage.save("temp_resumes/current_resume.pdf", file_obj)
        # Get the full absolute path to the file
        full_path = os.path.join(default_storage.location, file_name)

        try:
            # 2. Use your existing read_pdf function
            extracted_text = read_pdf(full_path)

            # 3. Use your existing predict function
            result = predict_fn(extracted_text)

            # 4. Clean up: Delete the temp file after processing
            if os.path.exists(full_path):
                os.remove(full_path)

            # Return the string result (e.g., "Python Developer" or "Invalid Resume")
            return HttpResponse(result)

        except Exception as e:
            # Ensure cleanup happens even if something crashes
            if os.path.exists(full_path):
                os.remove(full_path)
            return HttpResponse(f"Server Error: {str(e)}", status=500)

    return HttpResponse("Method not allowed", status=405)


def user_forgotpass(request):
    return render(request,'Company/forgotpassword.html')


def user_Forgot_password(request):
    email=request.POST['email']
    us=CompanyTable.objects.filter(email=email)
    if us.exists():
        try:
            lg = CompanyTable.objects.get(email=email)
            bb = User.objects.get(id=lg.LOGIN_id)
            password = random.randint(00000000, 99999999)
            bb.set_password(str(password))
            bb.save()

            sender_email = "iamaswinprasad@gmail.com"
            sender_password = "fytq nytp cuin gcrr"
            subject = "Forget Password From SignSpeak"

            body = f"Your New Password Is ({password}).Please Change Password After Login."

            msg = MIMEMultipart()

            msg['From'] = sender_email

            msg['To'] = email

            msg['Subject'] = subject

            msg.attach(MIMEText(body, 'plain'))

            server = smtplib.SMTP(host="smtp.gmail.com", port=587)

            server.starttls()

            server.login(sender_email, sender_password)

            server.sendmail(sender_email, email, msg.as_string())

            server.quit()

            print(f"Email sent successfully to {email}")
            return redirect('/myapp/login')

        except Exception as e:

            print(f"Error sending email: {e}")
            return redirect('/myapp/login')





def user_Forgot_app(request):
    email=request.POST['email']
    us=UserTable.objects.filter(email=email)
    if us.exists():
        try:
            lg = UserTable.objects.get(email=email)
            bb = User.objects.get(id=lg.LOGIN_id)
            password = random.randint(00000000, 99999999)
            bb.set_password(str(password))
            bb.save()

            sender_email = "iamaswinprasad@gmail.com"
            sender_password = "fytq nytp cuin gcrr"
            subject = "Forget Password From SignSpeak"

            body = f"Your New Password Is ({password}).Please Change Password After Login."

            msg = MIMEMultipart()

            msg['From'] = sender_email

            msg['To'] = email

            msg['Subject'] = subject

            msg.attach(MIMEText(body, 'plain'))

            server = smtplib.SMTP(host="smtp.gmail.com", port=587)

            server.starttls()

            server.login(sender_email, sender_password)

            server.sendmail(sender_email, email, msg.as_string())

            server.quit()

            print(f"Email sent successfully to {email}")
            return JsonResponse({"status":"ok"})

        except Exception as e:

            print(f"Error sending email: {e}")
            return JsonResponse({"status":"no"})

