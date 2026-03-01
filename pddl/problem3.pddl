(define (problem prontosaurus)
  (:domain prontosaurus)

  ;; Objects in the problem
  (:objects
    a1 - ambulance
    p1 p2 p3 p4 p5 p6 - patient
    h1 h2 h3 - hospital
    l00 l01 l02 l03 l10 l11 l12 l13 l20 l21 l22 l23 l30 l31 l32 l33 - location
  )

  ;; Initial state
  (:init
    (hospitalAt h1 l02)
    (hospitalAt h2 l20)
    (hospitalAt h3 l33)
    (patientAt p1 l00)
    (patientAt p2 l13)
    (patientAt p3 l23)
    (patientAt p4 l32)
    (patientAt p5 l03)
    (patientAt p6 l33)
    (ambulanceAt a1 l20)

    (suitable h3 p1)
    (suitable h1 p1)
    (suitable h2 p1)
    (suitable h2 p2)
    (suitable h1 p2)
    (suitable h2 p3)
    (suitable h1 p4)
    (suitable h2 p5)
    (suitable h1 p6)
    (suitable h2 p6)
    (suitable h3 p6)

    (Adj l00 l01)
    (Adj l00 l10)

    (Adj l10 l00)
    (Adj l10 l11)
    (Adj l10 l20)

    (Adj l20 l10)
    (Adj l20 l21)
    (Adj l20 l30)

    (Adj l30 l20)
    (Adj l30 l31)

    (Adj l01 l00)
    (Adj l01 l11)
    (Adj l01 l02)

    (Adj l11 l01)
    (Adj l11 l10)
    (Adj l11 l21)
    (Adj l11 l12)

    (Adj l21 l11)
    (Adj l21 l20)
    (Adj l21 l31)
    (Adj l21 l22)

    (Adj l31 l21)
    (Adj l31 l30)
    (Adj l31 l32)

    (Adj l02 l01)
    (Adj l02 l12)
    (Adj l02 l03)

    (Adj l12 l02)
    (Adj l12 l11)
    (Adj l12 l22)
    (Adj l12 l13)

    (Adj l22 l12)
    (Adj l22 l21)
    (Adj l22 l32)
    (Adj l22 l23)

    (Adj l32 l22)
    (Adj l32 l31)
    (Adj l32 l33)

    (Adj l03 l02)
    (Adj l03 l13)

    (Adj l13 l03)
    (Adj l13 l12)
    (Adj l13 l23)

    (Adj l23 l13)
    (Adj l23 l22)
    (Adj l23 l33)

    (Adj l33 l23)
    (Adj l33 l32)

  )

  ;; Goals
  (:goal
    (forall (?p - patient)
        (exists (?l - location ?h - hospital) 
            (and
                (patientAt ?p ?l)
                (hospitalAt ?h ?l)
                (suitable ?h ?p)
            )
        )
    )
  )
)