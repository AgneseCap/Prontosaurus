(define (domain prontosaurus)

  (:requirements :strips :typing :equality :universal-preconditions)

  (:types
    patient ambulance hospital location - object
  )

  (:predicates
    (pickedup ?a - ambulance ?p - patient)
    (dropped ?p - patient)
    (ambulanceat ?a - ambulance ?l - location)
    (patientat ?p - patient ?l - location)
    (suitable ?h - hospital ?p - patient)
    (hospitalat ?h - hospital ?l - location)
    (adj ?l1 - location ?l2 - location)
  )

  (:action pickup
    :parameters (?a - ambulance ?p - patient)
    :precondition
      (and
        (not (dropped ?p))
        (exists (?l - location)
          (and
            (ambulanceat ?a ?l)
            (patientat ?p ?l)
          )
        )
        (forall (?p1 - patient)
          (not (pickedup ?a ?p1))
        )
      )
    :effect
      (and
        (pickedup ?a ?p)
        (forall (?l - location)
          (when (patientat ?p ?l)
            (not (patientat ?p ?l))
          )
        )
      )
  )

  (:action drop
    :parameters (?a - ambulance ?p - patient)
    :precondition
      (and
        (pickedup ?a ?p)
        (exists (?l - location ?h - hospital)
          (and
            (ambulanceat ?a ?l)
            (hospitalat ?h ?l)
            (suitable ?h ?p)
          )
        )
      )
    :effect
      (and
        (not (pickedup ?a ?p))
        (dropped ?p)
        (forall (?l - location)
          (when (ambulanceat ?a ?l)
            (patientat ?p ?l)
          )
        )
      )
  )

  (:action drive
    :parameters (?a - ambulance ?l1 ?l2 - location)
    :precondition
      (and
        (ambulanceat ?a ?l1)
        (adj ?l1 ?l2)
      )
    :effect
      (and
        (not (ambulanceat ?a ?l1))
        (ambulanceat ?a ?l2)
      )
  )
)
