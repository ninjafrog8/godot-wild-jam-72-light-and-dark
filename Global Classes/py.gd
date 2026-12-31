class_name PythonSuperclass

func sum(array, empty_type = null):

	var total = empty_type

	for i in range(len(array)):
		if i == 0:
			total = array[0]
		else:
			total += array[i]
	return total

func cmp(array, modify_func = func(x, i): return x, validate_func = func(x,i): return true) -> Array[Variant]:
	var new = []

	var index = 0
	for val in array:
		if validate_func.call(val, index):
			new.append(modify_func.call(val, index))
		index += 1
	return new

func find(array, val_finding):
	var index = 0
	for val in array:
		if val == val_finding:
			return index
		val += 1

	return -1
