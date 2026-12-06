from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.metrics.pairwise import cosine_similarity

# Sample texts




import csv


file = open(r'C:\Users\VICTUS\PycharmProjects\MockInterviewer\myapp\example.csv',encoding='utf-8')

type(file)
csvreader = csv.reader(file)
header = []
header = next(csvreader)
#print(header)
x=[]
y=[]
i=0
for row in csvreader:
    if i!=0:
        y.append(row[0].lower())
        x.append(row[1].lower().replace("-"," "))
    i=i+1


def predict_fn(text1):
    vectorizer = TfidfVectorizer()

    sim=0
    op=""

    for i in range(len(x)):
        tfidf_matrix = vectorizer.fit_transform([text1, x[i]])

        # Compute cosine similarity
        similarity = cosine_similarity(tfidf_matrix[0:1], tfidf_matrix[1:2])

        if similarity[0][0]>sim:
            sim=similarity[0][0];
            op=y[i]
    return op