"""Solutions for Week 4 Python Task: Mutability, References, and Memory Model."""

import gc


def q1_mutable_vs_immutable() -> None:
    print("Question 1: Mutable vs. Immutable")
    # Mutable example: list
    fruits = ["apple", "banana"]
    fruits_id_before = id(fruits)
    fruits.append("cherry")
    print("List after append:", fruits)
    print("Same list id before & after?", fruits_id_before == id(fruits))

    # Immutable example: str
    greeting = "hello"
    greeting_id_before = id(greeting)
    updated_greeting = greeting + " world"
    print("Original string:", greeting)
    print("New string:", updated_greeting)
    print("Same string id before & after?", greeting_id_before == id(updated_greeting))
    print()


def q2_references_and_identity() -> None:
    print("Question 2: References and Object Identity ")
    a = [10, 20, 30]
    b = a
    c = [10, 20, 30]

    print("a is b:", a is b)
    print("a is c:", a is c)
    print("a == c:", a == c)
    print()


def q3_shared_references_and_side_effects() -> None:
    print("Question 3: Shared References and Side Effects")
    numbers = [1, 2, 3]
    values = numbers
    values.append(4)
    print("Shared reference -> numbers:", numbers)
    print("Shared reference -> values:", values)

    # Independent copy version
    safe_numbers = [1, 2, 3]
    safe_values = safe_numbers.copy()
    safe_values.append(4)
    print("Copied version -> safe_numbers:", safe_numbers)
    print("Copied version -> safe_values:", safe_values)
    print()


def update_list_in_place(items: list[int]) -> None:
    items.append(100)


def update_list_new(items: list[int]) -> list[int]:
    updated = list(items)
    updated.append(100)
    return updated


def q4_function_arguments_and_mutability() -> None:
    print("Question 4: Function Arguments and Mutability ")
    scores = [50, 60, 70]
    update_list_in_place(scores)
    print("After in-place update -> scores:", scores)

    base_scores = [50, 60, 70]
    new_scores = update_list_new(base_scores)
    print("After non-mutating update -> base_scores:", base_scores)
    print("Returned new list -> new_scores:", new_scores)
    print()


def q5_memory_management_and_gc() -> None:
    print("Question 5: Memory Management and Garbage Collection")
    data = [100, 200, 300]
    alias = data
    print("Before del alias -> data:", data, "| alias:", alias)

    del alias
    print("After del alias -> data still exists:", data)
    print("Current refcount of data (via sys.getrefcount):", __import__("sys").getrefcount(data))

    del data
    collected = gc.collect()
    print("After del data -> garbage collector run complete (unreachable objects collected:", f"{collected})")
    print()


if __name__ == "__main__":
    q1_mutable_vs_immutable()
    q2_references_and_identity()
    q3_shared_references_and_side_effects()
    q4_function_arguments_and_mutability()
    q5_memory_management_and_gc()