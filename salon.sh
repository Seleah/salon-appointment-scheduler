#!/bin/bash

PSQL="psql --username=freecodecamp --dbname=salon --tuples-only -c"

# echo $($PSQL "TRUNCATE customers,appointments RESTART IDENTITY")

echo -e "\n~~~~Welcome to the Salon!~~~~\n\n" ; 
sleep 1.5 ; 
echo -e "Let's make you an appointment.\nWhich service would you like to book?\n" ; 
sleep 0.5 

SERVICES=$($PSQL "SELECT service_id || ') ' || name FROM services;")

SERVICE_MENU() {
  # if redirected to this menu, print the reason, which was passed as an argument
  if [[ $1 ]]
  then
    echo -e "\n"
    for arg in "$@"; do
      echo "$arg"
    done
  fi

  # print the services available
  echo -e "\n$SERVICES\n\n" ; sleep 1 ; echo "Please enter the number of the desired service."
  read SERVICE_ID_SELECTED
  VERIFY_SERVICE_ID

}


VERIFY_SERVICE_ID() {

  SERVICE_SELECTED=$($PSQL "SELECT name FROM services WHERE service_id=$SERVICE_ID_SELECTED;")

  echo -e "\nGreat choice!$SERVICE_SELECTED it is."

  # if the service_id does not exist
  if [[ ! $SERVICE_SELECTED ]]
  then
    # send back to the service menu "I'm sorry, that service is not found. Please select a service from the list."
    SERVICE_MENU "I'm sorry, that service is not found." "Please select a service from the list."

  # if the service_id does exist
  else
    # continue with the process of making an appointment
    GET_CUSTOMER_PHONE

  fi
}

GET_CUSTOMER_PHONE() {
  if [[ $1 ]]
  then
    echo -e "\n$1\n"
  fi

  echo -e "Please enter your phone number. (format: XXX-XXX-XXXX)\n"
  read CUSTOMER_PHONE

  VERIFY_CUSTOMER_PHONE_FORMAT

}


PHONE_REGEX='^[0-9]{3}-[0-9]{3}-[0-9]{4}$'


VERIFY_CUSTOMER_PHONE_FORMAT() {

  # if formatted correctly
  if [[ $CUSTOMER_PHONE =~ $PHONE_REGEX ]]
  then
    # handle CUSTOMER_PHONE
    HANDLE_CUSTOMER_INFO
  # if not formatted correctly
  else
    # prompt them to enter it correctly
    GET_CUSTOMER_PHONE "Please make sure your phone number is formatted correctly."
  fi
}


HANDLE_CUSTOMER_INFO() {
  # check if customer exists before making the appointment
  CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone='$CUSTOMER_PHONE';")
  # if customer doesnt exist
  if [[ -z $CUSTOMER_NAME ]]
  then
    # get customer name
    echo -e "\nHi there! It looks like we haven't met. What is your name?\n"
    read CUSTOMER_NAME
    # add customer name to customers table
    INSERT_CUSTOMER_NAME_RESULT=$($PSQL "INSERT INTO customers(name, phone) VALUES ('$CUSTOMER_NAME', '$CUSTOMER_PHONE');")
    # echo $INSERT_CUSTOMER_NAME_RESULT

  fi

  # get customer_id
  CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone='$CUSTOMER_PHONE';")
  # make appointment
  echo -e "\nGreat to see you,"$CUSTOMER_NAME"!"

  MAKE_APPOINTMENT

}


MAKE_APPOINTMENT() {
  echo -e "\nWhen would you like to come in?\nPlease enter a time.\n"
  read SERVICE_TIME
  INSERT_APPOINTMENT_RESULT=$($PSQL "INSERT INTO appointments(time, customer_id, service_id) VALUES ('$SERVICE_TIME', $CUSTOMER_ID, $SERVICE_ID_SELECTED);")

  # echo $INSERT_APPOINTMENT_RESULT

  echo -e "I have put you down for a$SERVICE_SELECTED at $SERVICE_TIME, $CUSTOMER_NAME.\n"

  # VERIFY_SERVICE_TIME_FORMAT

}


VERIFY_SERVICE_TIME_FORMAT() {
  # TODO
  echo verify service time format

}



SERVICE_MENU
