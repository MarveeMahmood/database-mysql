# Week 3 exercises (bio database)

These are my exercises for week 3 in the backend and database course. All of them use the same small cinema database called bio, for a cinema called Ljuset.

## How to run

1. Run bio_setup.sql first. It creates the database with all tables and data.
2. Open the exercise file in DataGrip and run the parts one at a time.
3. Run bio_setup.sql again if you want to start over.

Note: bio_setup.sql drops the whole database, so procedures and triggers are also removed. Run them again from the exercise files after a reset.

## Files

- **bio_setup.sql**
  *(Creates the cinema: movies, genres, halls, screenings, customers and bookings.)*
- **ovning1.md** and **ovning1.sql**
  *(ER diagram, JOIN and transactions. How the tables connect, and how a booking is saved all at once or not at all.)*
- **ovning2.sql**
  *(Stored procedures. Ready-made jobs the app can call by name, like "book tickets" or "show today's program".)*
- **ovning3.sql**
  *(Triggers. Rules that run by themselves when data changes, and how they work together with procedures.)*
- **ovning4.sql**
  *(Views. Saved SELECTs with a name, like windows into the cinema that always show live data.)*
- **images**
  *(My ER diagrams, drawn in draw.io.)*

## Logic in the database

Procedures:
- **get_program**
  *(Shows all screenings on a date, like the program screen at the entrance.)*
- **movies_in_genre**
  *(Lists all movies in a genre, for example all dramas.)*
- **customer_bookings**
  *(Shows a customer's bookings with total price, like a receipt.)*
- **seats_left**
  *(Gives back how many free seats a screening has.)*
- **customer_spent**
  *(Gives back how much a customer has spent in total.)*
- **screening_stats**
  *(Gives back sold seats and income for one screening.)*
- **ticket_price**
  *(Changes the price by age. Kids under 12 pay half, 65+ get 30 % off.)*
- **can_book**
  *(Checks if a booking is possible before it is made: seats, money and that the screening exists.)*
- **book_tickets**
  *(Makes the whole booking in one call: saves the booking and takes the money.)*
- **cancel_booking**
  *(Cancels a booking and gives the money back, like a refund at the ticket desk.)*
- **customer_report**
  *(Shows a customer's bookings by reading from v_booking_details instead of writing JOINs.)*

Triggers:
- **trg_movie_before_insert**
  *(Fixes the age limit to 0, 7, 11 or 15 and removes extra spaces in the title.)*
- **trg_customer_before_insert**
  *(Cleans new emails: no spaces and small letters, so the same person can't register twice.)*
- **trg_customer_before_update**
  *(Does the same cleaning when an email is changed.)*
- **trg_screening_before_insert**
  *(A new screening gets its free seats from the hall size, whatever the app sends.)*
- **trg_screening_before_update**
  *(Stops ticket prices under 50 kr.)*
- **trg_screening_after_update**
  *(Writes every price change in a log with old price, new price and time.)*
- **trg_booking_after_insert**
  *(Lowers the free seats when someone books.)*
- **trg_booking_after_update**
  *(Moves the seats when a booking is changed or moved to another screening.)*
- **trg_booking_after_delete**
  *(Gives the seats back when a booking is cancelled.)*
- **trg_review_before_insert**
  *(Only lets customers review a movie they have booked.)*

Views:
- **v_program**
  *(The program: screenings with movie, hall, time, price and free seats.)*
- **v_booking_details**
  *(Every booking with customer, movie, time, seats and total price.)*
- **v_customer_summary**
  *(Each customer's number of bookings, seats and total spent, even customers with no bookings.)*
- **v_occupancy**
  *(How full each screening is, in percent.)*

Constraints:
- **primary keys and foreign keys**
  *(Every row has its own id, and a booking can only point to a customer and screening that exist.)*
- **UNIQUE on email**
  *(One email, one customer.)*
- **NOT NULL**
  *(Important fields like name and email can't be empty.)*
- **CHECK**
  *(Simple rules like no negative seats, no negative balance and stars only 1 to 5.)*

The seats left on a screening are updated by the booking triggers, not by the app or the procedures.

## About the comments

The fun comments in English are just for my own learning. They helped me remember the concepts, and especially the difference between them, like procedure vs trigger. The answers to the questions are in Swedish.

## Just for fun

I can't go to the cinema anymore without thinking about triggers and having flashbacks of error 3819, while holding popcorn in one hand 😁🍿
