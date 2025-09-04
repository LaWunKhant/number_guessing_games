#!/bin/bash

# Set password for automatic authentication
export PGPASSWORD=password

PSQL="psql -h localhost --username=freecodecamp --dbname=number_guess -t --no-align -c"

# Generate random number between 1 and 1000
SECRET_NUMBER=$((RANDOM % 1000 + 1))

echo "Enter your username:"
read USERNAME

# Check if username exists in database
USER_INFO=$($PSQL "SELECT username, games_played, best_game FROM users WHERE username='$USERNAME'")

if [[ -z $USER_INFO ]]
then
  # New user
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  # Insert new user into database
  INSERT_USER_RESULT=$($PSQL "INSERT INTO users(username, games_played, best_game) VALUES('$USERNAME', 0, 0)")
else
  # Existing user
  USERNAME_DB=$(echo $USER_INFO | cut -d'|' -f1)
  GAMES_PLAYED=$(echo $USER_INFO | cut -d'|' -f2)
  BEST_GAME=$(echo $USER_INFO | cut -d'|' -f3)
  echo "Welcome back, $USERNAME_DB! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

# Start guessing game
echo "Guess the secret number between 1 and 1000:"
NUMBER_OF_GUESSES=0

while true
do
  read GUESS
  ((NUMBER_OF_GUESSES++))
  
  # Check if input is an integer
  if [[ ! $GUESS =~ ^[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
    continue
  fi
  
  # Check guess against secret number
  if [[ $GUESS -eq $SECRET_NUMBER ]]
  then
    echo "You guessed it in $NUMBER_OF_GUESSES tries. The secret number was $SECRET_NUMBER. Nice job!"
    
    # Update user stats in database
    # Get current stats
    USER_STATS=$($PSQL "SELECT games_played, best_game FROM users WHERE username='$USERNAME'")
    CURRENT_GAMES=$(echo $USER_STATS | cut -d'|' -f1)
    CURRENT_BEST=$(echo $USER_STATS | cut -d'|' -f2)
    
    NEW_GAMES=$((CURRENT_GAMES + 1))
    
    # Update best game if this is better or if it's the first game
    if [[ $CURRENT_BEST -eq 0 || $NUMBER_OF_GUESSES -lt $CURRENT_BEST ]]
    then
      NEW_BEST=$NUMBER_OF_GUESSES
    else
      NEW_BEST=$CURRENT_BEST
    fi
    
    # Update database
    UPDATE_RESULT=$($PSQL "UPDATE users SET games_played=$NEW_GAMES, best_game=$NEW_BEST WHERE username='$USERNAME'")
    
    break
  elif [[ $GUESS -gt $SECRET_NUMBER ]]
  then
    echo "It's lower than that, guess again:"
  else
    echo "It's higher than that, guess again:"
  fi
done