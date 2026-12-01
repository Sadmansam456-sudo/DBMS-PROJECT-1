# School database ER diagram

This diagram is based on the table definitions and constraints in [`school-1.sql`](../school-1.sql).
`PK` marks a primary key and `FK` marks a declared foreign key. Relationships with an optional
end reflect nullable foreign-key columns.

```mermaid
erDiagram
    STUDENT {
        int Student_ID PK
        varchar Full_Name
        date DOB
        enum Gender
        varchar Address
        date Admission_Date
        varchar Status
    }

    CLASS {
        int Class_ID PK
        varchar Class_Name
        int Academic_Year
        varchar Section
    }

    ATTENDANCE_RECORD {
        int Attendance_ID PK
        int Student_ID FK
        int Class_ID FK
        date Attendance_Date
        varchar Attendance_Status
    }

    EXAMINATION {
        int Exam_ID PK
        varchar Exam_Name
        date Exam_Date
        int Total_Marks
        varchar Academic_Term
        int Class_ID FK
    }

    EXAM_LOG {
        int Log_ID PK
        int Exam_ID
        varchar Exam_Name
        date Exam_Date
        int Total_Marks
        varchar Academic_Term
        int Class_ID
        datetime Deletion_DateTime
    }

    FEE_PAYMENT {
        int Payment_ID PK
        int Student_ID FK
        varchar Fee_Type
        decimal Amount
        date Payment_Date
        varchar Payment_Status
    }

    GUARDIAN {
        varchar Guardian_Name
        int Guardian_Phone
        int Student_ID PK, FK
    }

    RESULT {
        int Result_ID PK
        int Student_ID FK
        int Exam_ID FK
        int Subject_ID FK
        decimal Marks_Obtained
        varchar Grade
        decimal GPA
        varchar Remarks
    }

    SUBJECT {
        int Subject_ID PK
        varchar Subject_Name
        varchar Subject_Code
        decimal Credit_Hours
    }

    SUBJECT_ASSIGNMENT {
        int Assignment_ID PK
        int Class_ID FK
        int Subject_ID FK
        int Teacher_ID FK
    }

    TEACHER {
        int Teacher_ID PK
        varchar Full_Name
        varchar Qualification
        varchar Specialization
        int Phone_Number
        varchar Email
        date Joining_Date
    }

    STUDENT o|--o{ ATTENDANCE_RECORD : has
    CLASS o|--o{ ATTENDANCE_RECORD : records
    CLASS o|--o{ EXAMINATION : schedules
    STUDENT o|--o{ FEE_PAYMENT : makes
    STUDENT ||--o| GUARDIAN : has
    STUDENT o|--o{ RESULT : receives
    EXAMINATION o|--o{ RESULT : contains
    SUBJECT o|--o{ RESULT : grades
    CLASS o|--o{ SUBJECT_ASSIGNMENT : includes
    SUBJECT o|--o{ SUBJECT_ASSIGNMENT : assigns
    TEACHER o|--o{ SUBJECT_ASSIGNMENT : teaches
```

`exam_log.Exam_ID` and `exam_log.Class_ID` are copied values, not declared foreign keys.
The `Store_Deleted_Exam` trigger writes an examination snapshot to `exam_log` after an
examination is deleted.
