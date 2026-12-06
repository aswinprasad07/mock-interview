from django.db import models
from django.contrib.auth.models import User
# Create your models here.
class CompanyTable(models.Model):
    name = models.CharField(max_length=200)
    email = models.CharField(max_length=200)
    est_date = models.DateField()
    type = models.CharField(max_length=200)
    logo = models.FileField()
    post = models.CharField(max_length=200)
    pin = models.IntegerField()
    website = models.CharField(max_length=200)
    state = models.CharField(max_length=200)
    phone = models.BigIntegerField()
    proof = models.FileField()
    district = models.CharField(max_length=200)
    status = models.CharField(max_length=200)
    LOGIN = models.ForeignKey(User,on_delete=models.CASCADE)

class UserTable(models.Model):
    name = models.CharField(max_length=200)
    email = models.CharField(max_length=200)
    dob = models.DateField()
    gender = models.CharField(max_length=200)
    photo = models.FileField()
    place = models.CharField(max_length=200)
    post = models.CharField(max_length=200)
    pin = models.IntegerField()
    state = models.CharField(max_length=200)
    phone = models.BigIntegerField()
    resume = models.FileField()
    city = models.CharField(max_length=200)
    LOGIN = models.ForeignKey(User,on_delete=models.CASCADE)

class VaccancyTable(models.Model):
    position = models.CharField(max_length=200)
    no_of_vaccancy = models.IntegerField()
    start = models.DateField()
    end = models.DateField()
    COMPANY = models.ForeignKey(CompanyTable,on_delete=models.CASCADE)


class InterviewQuestions(models.Model):
    VACCANCY = models.ForeignKey(VaccancyTable, on_delete=models.CASCADE)
    question=models.TextField()
    answer=models.TextField()

class TestTable(models.Model):
    test_name = models.CharField(max_length=200)
    test_type = models.CharField(max_length=200)
    start = models.TimeField()
    end = models.TimeField()
    date = models.DateField()
    status = models.CharField(max_length=200)
    VACCANCY = models.ForeignKey(VaccancyTable,on_delete=models.CASCADE)

class CandidateTable(models.Model):
    status = models.CharField(max_length=200)
    date = models.DateField()
    VACCANCY = models.ForeignKey(VaccancyTable,on_delete=models.CASCADE)
    USER = models.ForeignKey(UserTable,on_delete=models.CASCADE)

class QuestionTable(models.Model):
    question = models.CharField(max_length=200)
    option1 = models.CharField(max_length=200)
    option2 = models.CharField(max_length=200)
    option3 = models.CharField(max_length=200)
    option4 = models.CharField(max_length=200)
    answer = models.CharField(max_length=200)
    TEST = models.ForeignKey(TestTable,on_delete=models.CASCADE)

class MarkTable(models.Model):
    mark = models.CharField(max_length=200)
    answer = models.CharField(max_length=400)
    USER = models.ForeignKey(UserTable,on_delete=models.CASCADE)
    QUESTION = models.ForeignKey(QuestionTable,on_delete=models.CASCADE)

class ActivityTable(models.Model):
    activity = models.CharField(max_length=200)
    details = models.CharField(max_length=200)
    type = models.CharField(max_length=200)
    time = models.TimeField()
    date = models.DateField()
    USER = models.ForeignKey(UserTable, on_delete=models.CASCADE)
    TEST = models.ForeignKey(TestTable, on_delete=models.CASCADE)

class MockInterviewTable(models.Model):
    CANDIDATE=models.ForeignKey(CandidateTable,on_delete=models.CASCADE)
    InterviewQuestions=models.ForeignKey(InterviewQuestions,on_delete=models.CASCADE)
    answer=models.CharField(max_length=300)
    mark=models.IntegerField()
    action=models.CharField(max_length=300)
    emotion=models.CharField(max_length=300)

class InterviewTable(models.Model):
    type = models.CharField(max_length=200)
    link = models.CharField(max_length=200)
    time = models.TimeField()
    date = models.DateField()
    VACCANCY = models.ForeignKey(VaccancyTable,on_delete=models.CASCADE)
    CANDIDATE = models.ForeignKey(CandidateTable, on_delete=models.CASCADE)

class ChatTable(models.Model):
    message = models.CharField(max_length=700)
    date = models.DateTimeField(auto_now_add=True)  # Use DateTimeField for precise timestamps
    sender = models.ForeignKey(User, on_delete=models.CASCADE, related_name='sent_messages')
    receiver = models.ForeignKey(User, on_delete=models.CASCADE, related_name='received_messages')



class ReviewTable(models.Model):
    review = models.CharField(max_length=200)
    rating = models.FloatField()
    date = models.DateField()
    USER = models.ForeignKey(UserTable, on_delete=models.CASCADE)
    COMPANY = models.ForeignKey(CompanyTable, on_delete=models.CASCADE)

class FeedbackTable(models.Model):
    feedback = models.CharField(max_length=500)
    date = models.DateField()
    USER = models.ForeignKey(UserTable, on_delete=models.CASCADE)

class ComplaintTable(models.Model):
    complaint = models.CharField(max_length=500)
    reply = models.CharField(max_length=500)
    status = models.CharField(max_length=500)
    date = models.DateField()
    USER = models.ForeignKey(UserTable, on_delete=models.CASCADE)
    COMPANY = models.ForeignKey(CompanyTable, on_delete=models.CASCADE)