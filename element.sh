#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=periodic_table -t --no-align -c"

# 1. Check if argument is empty
if [[ -z $1 ]]
then
  echo "Please provide an element as an argument."
  exit
fi

# 2. Query the database based on input type
if [[ $1 =~ ^[0-9]+$ ]]
then
  ELEMENT_DATA=$($PSQL "SELECT atomic_number, name, symbol, type, atomic_mass, melting_point_celsius, boiling_point_celsius FROM elements JOIN properties USING(atomic_number) JOIN types USING(type_id) WHERE atomic_number = $1")
else
  ELEMENT_DATA=$($PSQL "SELECT atomic_number, name, symbol, type, atomic_mass, melting_point_celsius, boiling_point_celsius FROM elements JOIN properties USING(atomic_number) JOIN types USING(type_id) WHERE symbol = '$1' OR name = '$1'")
fi

# 3. If element not found
if [[ -z $ELEMENT_DATA ]]
then
  echo "I could not find that element in the database."
  exit
fi

# 4. Format and print the output
IFS="|" read ATOMIC_NUMBER NAME SYMBOL TYPE MASS MELTING BOILING <<< "$ELEMENT_DATA"

# Format mass to strip any lingering trailing zeros (e.g., 1.00800 -> 1.008)
CLEAN_MASS=$(echo $MASS | sed -r 's/\.?0+$//')

echo "The element with atomic number $ATOMIC_NUMBER is $NAME ($SYMBOL). It's a $TYPE, with a mass of $CLEAN_MASS amu. $NAME has a melting point of $MELTING celsius and a boiling point of $BOILING celsius."