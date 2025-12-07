#!/bin/bash

# Conectar a la base de datos y mostrar servicios
PSQL="psql --username=freecodecamp --dbname=salon -t --no-align -c"

# Función para mostrar servicios
MENU() {
  echo -e "\nAvailable services:"
  $PSQL "SELECT service_id, name FROM services ORDER BY service_id;" | while IFS="|" read SERVICE_ID SERVICE_NAME
  do
    echo "$SERVICE_ID) $SERVICE_NAME"
  done
}

# Main script
while true
do
  # Mostrar menú
  MENU

  # Solicitar servicio
  echo -e "\nEnter service ID:"
  read SERVICE_ID_SELECTED

  # Validar si el servicio existe
  SERVICE_NAME=$($PSQL "SELECT name FROM services WHERE service_id = $SERVICE_ID_SELECTED")
  if [[ -z $SERVICE_NAME ]]
  then
    echo "That service does not exist. Please try again."
    continue
  else
    break
  fi
done

# Solicitar teléfono
echo -e "\nEnter your phone number:"
read CUSTOMER_PHONE

# Buscar si el cliente ya existe
CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE'")

# Si no existe, pedir nombre y crear nuevo cliente
if [[ -z $CUSTOMER_ID ]]
then
  echo -e "\nEnter your name:"
  read CUSTOMER_NAME
  
  # Insertar nuevo cliente
  INSERT_CUSTOMER_RESULT=$($PSQL "INSERT INTO customers(phone, name) VALUES('$CUSTOMER_PHONE', '$CUSTOMER_NAME')")
  
  # Obtener el ID del nuevo cliente
  CUSTOMER_ID=$($PSQL "SELECT customer_id FROM customers WHERE phone = '$CUSTOMER_PHONE'")
else
  # Si existe, obtener su nombre
  CUSTOMER_NAME=$($PSQL "SELECT name FROM customers WHERE phone = '$CUSTOMER_PHONE'")
fi

# Solicitar hora
echo -e "\nEnter the time for your appointment:"
read SERVICE_TIME

# Insertar la cita en la tabla appointments
INSERT_APPOINTMENT_RESULT=$($PSQL "INSERT INTO appointments(customer_id, service_id, time) VALUES($CUSTOMER_ID, $SERVICE_ID_SELECTED, '$SERVICE_TIME')")

# Mostrar mensaje de confirmación
echo "I have put you down for a $SERVICE_NAME at $SERVICE_TIME, $CUSTOMER_NAME."