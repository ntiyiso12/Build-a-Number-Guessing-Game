#!/bin/bash
# number guessing game script

# PSQL command for number_guess DB
PSQL="psql --username=freecodecamp --dbname=number_guess -t --no-align -c"

# Ensure database exists (attempt to create, ignore error if it already exists)
psql --username=freecodecamp --dbname=postgres -c "CREATE DATABASE number_guess" 2>/dev/null

# Ensure users table exists
$PSQL "CREATE TABLE IF NOT EXISTS users(username VARCHAR(22) PRIMARY KEY, games_played INT DEFAULT 0, best_game INT)" 2>/dev/null

echo "Enter your username:"
read USERNAME

USER_DATA=$($PSQL "SELECT games_played,best_game FROM users WHERE username='$USERNAME'")

if [[ -z $USER_DATA ]]
then
  echo "Welcome, $USERNAME! It looks like this is your first time here."
  $PSQL "INSERT INTO users(username, games_played, best_game) VALUES('$USERNAME', 0, NULL)" >/dev/null
else
  IFS="|" read GAMES_PLAYED BEST_GAME <<< "$USER_DATA"
  echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
fi

# Generate secret number between 1 and 1000
SECRET=$(( RANDOM % 1000 + 1 ))
GUESS_COUNT=0

echo "Guess the secret number between 1 and 1000:"
while read GUESS
do
  # validate integer
  if [[ ! $GUESS =~ ^[0-9]+$ ]]
  then
    echo "That is not an integer, guess again:"
    continue
  fi

  (( GUESS_COUNT++ ))

  if (( GUESS > SECRET ))
  then
    echo "It's lower than that, guess again:"
  elif (( GUESS < SECRET ))
  then
    echo "It's higher than that, guess again:"
  else
    echo "You guessed it in $GUESS_COUNT tries. The secret number was $SECRET. Nice job!"

    # Update user's stats
    # increment games_played
    $PSQL "UPDATE users SET games_played = games_played + 1 WHERE username = '$USERNAME'" >/dev/null

    # update best_game if null or current attempt is better
    CURRENT_BEST=$($PSQL "SELECT best_game FROM users WHERE username='$USERNAME'")
    if [[ -z $CURRENT_BEST || $CURRENT_BEST == "" ]]
    then
      $PSQL "UPDATE users SET best_game = $GUESS_COUNT WHERE username = '$USERNAME'" >/dev/null
    else
      if (( GUESS_COUNT < CURRENT_BEST ))
      then
        $PSQL "UPDATE users SET best_game = $GUESS_COUNT WHERE username = '$USERNAME'" >/dev/null
      fi
    fi

    break
  fi
done
# End of file
