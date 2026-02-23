#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"
echo "Enter your username:"
read USERNAME

#obtener info del usuario de la db
IFS="|" read USER_ID GAMES_PLAYED BEST_GAME <<< "$($PSQL "SELECT user_id,games_played,best_game FROM users WHERE name='$USERNAME'")"
#si el usuario no esta registrado en la db
if [[ -z $USER_ID ]] 
then
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  #agregar usuario a la base de datos
  INSERT_USER_RES=$($PSQL "INSERT INTO users(name,games_played,best_game) VALUES ('$USERNAME',0,0)")
  USER_ID=($PSQL "SELECT user_id FROM users WHERE name='$USERNAME'")
  GAMES_PLAYED=0
  BEST_GAME=0
else
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

#inicia el juego
NUMBER=$(( RANDOM % 1000 + 1 ))
echo "Guess the secret number between 1 and 1000:"
read NUMBER_GUESSED
NUMBER_OF_GUESSES=1
#si el input no es un numero
while [[ ! $NUMBER_GUESSED =~ ^[0-9]+$ ]]
do
  echo "That is not an integer, guess again:"
  read NUMBER_GUESSED
done
#comparar el numero
while (( NUMBER != NUMBER_GUESSED ))
do
  if (( NUMBER_GUESSED > NUMBER ))
  then
    echo "It's lower than that, guess again:"
  else
    echo "It's higher than that, guess again:"
  fi
  read NUMBER_GUESSED
  (( NUMBER_OF_GUESSES++ ))
done
#el numero fue adivinado
echo "You guessed it in $NUMBER_OF_GUESSES tries. The secret number was $NUMBER. Nice job!"
#agregar puntuacion al usuario
(( GAMES_PLAYED++ ))
UPDATE_GAMES_RES=$($PSQL "UPDATE users SET games_played=$GAMES_PLAYED WHERE name='$USERNAME'")
#si marco un nuevo record
if (( NUMBER_OF_GUESSES < BEST_GAME || BEST_GAME == 0))
then
  UPDATE_BEST_GAME_RES=$($PSQL "UPDATE users SET best_game=$NUMBER_OF_GUESSES WHERE name='$USERNAME'")
fi