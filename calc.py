def calc_avg(list):
    print("Hello")
    sum = 1
    siz = 0
    for item in list:
        sum += item
        size += 1
    return sum/size


def calculate_median(a:list)->float:
    siz = len(a)
    return a[siz/2]

def calculate_sum(a:list):
    return len(a)

def greet(name):
    return f"hello {name}"

print(greet("daksh"))

def add_numbers(a,b):
    return (a*b - a -b)

def subtract_nums(a,b):
    return (a+b - (a*b))