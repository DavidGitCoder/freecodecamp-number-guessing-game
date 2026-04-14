#!/bin/bash
PSQL="psql --username=freecodecamp --dbname=number_guess -t -A -c"

# generate a random number from 1 to 1000
RANDOM_NUM=$(( RANDOM % 1000 + 1 ))

# MAIN() {
  echo "Enter your username:"
  read USERNAME

    # if USERNAME exists
    USER_ID="$($PSQL "SELECT user_id FROM users WHERE name='$USERNAME'; ")"
    if [[ -n $USER_ID ]]
    then
      USER_STATS="$($PSQL "SELECT COUNT(*) AS games_played, MIN(guesses) AS best_game FROM games WHERE user_id=$USER_ID; ")"
      IFS="|" read GAMES_PLAYED BEST_GAME <<< $USER_STATS
      echo "Welcome back, $USERNAME! You have played $GAMES_PLAYED games, and your best game took $BEST_GAME guesses."
     else
        # if new USERNAME
        echo "Welcome, $USERNAME! It looks like this is your first time here."
        # insert new user
        INSERT_USER="$($PSQL "INSERT INTO users(name) VALUES ('$USERNAME');")"    
    fi
    # guess the number
    NUMBER=0
    GUESSES=0
    echo "Guess the secret number between 1 and 1000:\n"
    until (( $NUMBER == $RANDOM_NUM ))
    do
      read NUMBER
      if [[ $NUMBER  =~ [0-9]+ ]]
      then
        (( GUESSES++ ))

        if (( $NUMBER > $RANDOM_NUM ))
        then
          echo "It's lower than that, guess again:"
        elif (( $NUMBER < $RANDOM_NUM ))
        then
          echo "It's higher than that, guess again:"
        else
          echo "You guessed it in $GUESSES tries. The secret number was $RANDOM_NUM. Nice job!";
          # insert game
          INSERT_GAME="$($PSQL "INSERT INTO games (random_number_to_guess, guesses, user_id) VALUES ($RANDOM_NUM, $GUESSES, (SELECT user_id FROM users WHERE name='$USERNAME'))")"
          exit
        fi
      else
        echo "That is not an integer, guess again:"
      fi 
    done


# MAIN
