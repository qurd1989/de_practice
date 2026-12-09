a = 0
b = 2
while a < 4:
     print("-----------")
     a += 1
     b -= 1
     try:
            print(b / a)
     except ZeroDivisionError:
            print("Division by zero is not allowed.")
            continue
     finally:
         print("{0}, {1}".format(a, b))

     print("{0}, {1} - main loop ".format(a, b))

