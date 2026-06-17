#!/bin/bash

PSQL="psql -X --username=freecodecamp --dbname=salon --no-align --tuples-only -c"

SERVICES() {
  if [[ $1 ]]
  then
    echo -e "\n$1"
  fi

  $PSQL "SELECT service_id, name FROM services ORDER BY service_id" |
  while IFS="|" read SERVICE_ID SERVICE_NAME
  do
    echo "$SERVICE_ID) $SERVICE_NAME"
  done

  read SERVICE_ID_SELECTED
  SERVICE_ID_SELECTED=$($PSQL "SELECT service_id FROM services WHERE service_id='$SERVICE_ID_SELECTED'")

  if [[ -z $SERVICE_ID_SELECTED ]]
  then
    SERVICES "I could not find that service. What would you like today?"
  fi
}


echo -e "\nWelcome to Pia's Salon!" 
SERVICES

SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id='$SERVICE_ID_SELECTED'")
echo -e "\nOkay great. What's your phone number?"
read CUSTOMER_PHONE
CUSTOMER_PHONE_EXISTS=$($PSQL "SELECT phone FROM customers WHERE phone = '$CUSTOMER_PHONE'")
if [[ -z $CUSTOMER_PHONE_EXISTS ]] 
then
  echo -e "\nWhat's your name?"
  read CUSTOMER_NAME
  echo -e "\nGot it. Lemme add you to our group"
  INSERT_CUSTOMER=$($PSQL "INSERT INTO customers (name, phone) VALUES ('$CUSTOMER_NAME', '$CUSTOMER_PHONE')")
  CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE'")
else
  echo -e "\n Okay great." 
  CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE'")
  CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone='$CUSTOMER_PHONE'")
fi
echo -e "\nWhat time would you like your $SERVICE_NAME, $CUSTOMER_NAME?"
read SERVICE_TIME  

# insert appointment details
INSERT_APPT=$($PSQL "INSERT INTO appointments (customer_id, service_id, time) VALUES ($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME')")

CUSTOMER_NAME=$(echo $CUSTOMER_NAME | sed 's/^ *//')
SERVICE_NAME=$(echo $SERVICE_NAME | sed 's/^ *//')
echo -e "\nI have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."


