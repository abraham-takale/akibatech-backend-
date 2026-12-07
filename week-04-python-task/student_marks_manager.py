"""Practical Mini-Project: Student Marks Manager."""


def manage_student_marks() -> None:
    # 1. Create a list containing at least five student marks
    original_marks = [75, 80, 65, 90, 85]

    # 2. Assign the original list to a second variable (shared reference)
    shared_marks = original_marks

    # 3. Create an independent copy of the original list
    copied_marks = original_marks.copy()

    # 4. Add a new mark (95) to the copied list without modifying original_marks
    copied_marks.append(95)

    # 5. Display all three lists
    print(f"Original marks: {original_marks}")
    print(f"Shared reference: {shared_marks}")
    print(f"Copied marks: {copied_marks}")
    print()

    # 6. Compare using `is` (identity) and `==` (value equality)
    print(f"Original and shared reference are identical: {original_marks is shared_marks}")
    print(f"Original and copied lists have equal values: {original_marks == copied_marks}")
    print(f"Original and copied lists are identical: {original_marks is copied_marks}")


if __name__ == "__main__":
    manage_student_marks()