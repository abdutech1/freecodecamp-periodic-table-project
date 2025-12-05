#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"

# Function to get the element data and format the output
GET_ELEMENT_INFO() {
  local QUERY="SELECT e.atomic_number, e.name, e.symbol, p.atomic_mass, 
                      p.melting_point_celsius, p.boiling_point_celsius, t.type
               FROM elements e
               JOIN properties p USING (atomic_number)
               JOIN types t ON p.type_id = t.type_id
               WHERE e.atomic_number::text = '$1' 
                  OR e.symbol ILIKE '$1' 
                  OR e.name ILIKE '$1';"

  local RESULT=$($PSQL "$QUERY")

  # Critical: clean the output perfectly
  ELEMENT_DATA=$(echo "$RESULT" | xargs)

  if [[ -z $ELEMENT_DATA ]]; then
    echo "I could not find that element in the database."
    return
  fi

  IFS='|' read -r ATOMIC_NUMBER NAME SYMBOL ATOMIC_MASS MP BP TYPE <<< "$ELEMENT_DATA"

  echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $ATOMIC_MASS amu. $NAME has a melting point of $MP celsius and a boiling point of $BP celsius."
}

# --- Main Script Logic ---

if [[ -z $1 ]]
then
  echo "Please provide an element as an argument."
else
  GET_ELEMENT_INFO "$1"
fi