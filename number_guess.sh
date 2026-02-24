#!/bin/bash

#Connect bash script to database
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

#Number Randomizer
RANDOM_NUMBER=$((1 + RANDOM % 1000))

#Ask User to enter username
while [[ -z "$USERNAME" ]]
do
  echo -e "\nEnter your username:\n"
  read USERNAME
done

#Variable that will check if username already present
NAME=$($PSQL "SELECT username FROM users WHERE username='$USERNAME';")

#Check if username already present in the database as well as update the games played and the fewest number used to guess
if [[ -n "$NAME" ]]
 then
  GAMES_PLAYED=$($PSQL"SELECT games_played FROM users WHERE username='$USERNAME';")

  BEST_GAME=$($PSQL"SELECT best_game FROM users WHERE username='$USERNAME';")

  echo -e "\nWelcome back, $NAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses.\n"
  
  UPDATE_TOTAL_NUMBER=$($PSQL"UPDATE users SET games_played=$GAMES_PLAYED+1 WHERE username='$USERNAME'";)
else
 echo -e "\nWelcome, $USERNAME! It looks like this is your first time here.\n"
 INSERTED_USERS=$($PSQL"INSERT INTO users(username,games_played,best_game) VALUES('$USERNAME',1,1000);")
fi

#Allow user to enter a random number

echo -e "\nGuess the secret number between 1 and 1000:\n"

#Logic to check if the number guessed is lower or higher
NUMBER_OF_GUESSES=0 

while [[ $RANDOM_NUMBER != $SECRET_NUMBER ]]
do
  ((NUMBER_OF_GUESSES++))
  read SECRET_NUMBER
  if ! [[  "$SECRET_NUMBER" =~ ^[0-9]+$ ]]
  then
   echo -e "\nThat is not an integer, guess again:\n"
  elif [[ "$RANDOM_NUMBER" -lt "$SECRET_NUMBER" ]]
  then 
    echo -e "\nIt's lower than that, guess again:\n"
  elif [[ "$RANDOM_NUMBER" -gt "$SECRET_NUMBER" ]]
  then
    echo -e "\nIt's higher than that, guess again:\n"
  else
   echo -e "\nYou guessed it in $NUMBER_OF_GUESSES tries. The secret number was $SECRET_NUMBER. Nice job!\n"
   break
  fi
done


#Below if statement that will change the best_game by updating it with the fewest number of guesses

BEST_GAME=$($PSQL"SELECT best_game FROM users WHERE username='$USERNAME';") #Connects Username to Best_game in order to match the player's name
if [[ "$NUMBER_OF_GUESSES" -lt "$BEST_GAME" ]]
then
 UPDATE_NUMBER_OF_GUESSES=$($PSQL"UPDATE users SET best_game=$NUMBER_OF_GUESSES WHERE username='$USERNAME';") #Update the database as soon as the player wins a game with fewest guesses.
fi

