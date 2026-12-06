def respcouncil(request):

    print(request.POST,"=====================================")
    lid = request.POST['lid']

    print(lid,"ggggggggggggggg")
    ob = studentTbl.objects.get(LOGIN__id=lid)
    kk = ob.id
    from django.db import connection
    cursor = connection.cursor()

    # Get the next unanswered question
    # cursor.execute("SELECT MIN(qid_id) FROM depresion_app_council_result WHERE uid_id=%s", [kk])
    cursor.execute("SELECT MIN(qid_id) FROM `myapp_student_result` WHERE uid_id=%s", [kk])
    next_question_id = cursor.fetchone()[0]

    print(next_question_id, "---------------------------")

    result = []

    # Check if all questions are answered
    total_questions = questionTbl.objects.count()
    answered_questions = student_result.objects.filter(uid_id=kk).count()

    print(f"Total Questions: {total_questions}, Answered Questions: {answered_questions}")

    if answered_questions >= total_questions:
        # All questions answered, calculate average score
        # average_score = council_result.objects.filter(uid_id=kk).aggregate(Avg('score'))['score__avg']
        # if 1 <= average_score <= 2:
        #     avg = "you are very depressed.please consult a doctor"
        # elif 2 <= average_score <= 3:
        #     avg ="you are depressed.but you can overcome by doing meditations,hearing positive musics,reading books etc"
        # elif 3 <= average_score <= 4:
        #     avg="you are at the verge of getting depressed.try to do some meditations"
        # elif 4 <= average_score <= 5:
        #     avg="keep yourself motivated and be happy"
        # else:
        #     avg="you are a happy person.Make others too happy"
        #
        # print(f"Average Score: {avg}")
        avg="no"

        # result.append({
        #     "fromId": 0,
        #     "toId": lid,
        #     "msg": avg,
        #     # "msg": f"All questions answered. Your average score is {average_score:.2f}.",  # Average score message
        #     "qid": None  # No new question
        # })


        ob=student_result.objects.filter(uid__LOGIN__id=lid)
        resume_text=""
        for i in ob:

            resume_text=resume_text+i.res



        res = predict(resume_text)
        print(res, "=================================================")

        result.append({
            "fromId": 0,
            "toId": lid,
            "msg": "QUESTION FINISHED.\nYOUR CARREIR:"+res,
            # "msg": f"All questions answered. Your average score is {average_score:.2f}.",  # Average score message
            "qid": None,  # No new question
            "st": res  # No new question
        })

        ob.delete()
        return JsonResponse(result, safe=False)