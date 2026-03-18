DATA TYPES:

customers:

customer_email & customer_number must be unique

addresses:

state must be 'AL','AK', ... (state abbreviation to 2 characters)

payment_methods:

card_type must be 'mastercard', 'visa', 'american express', 'chase',
'discover', 'jcb', 'union pay'

orders:

order_status must be 'pending', 'awaiting_payment', 'paid', 'delivered',
'cancelled', 'shipped'

expected_delivery date \> shipment_date

shipment_date & expected_delivery_date may be null

order_items:

quantity must be \> 0

books:

book_price must be \> 0

authors:

author_name must be unique

book_authors:

FUNCTIONS:

add_book(

b_name text,

b_price numeric(5,2),

quant integer,

a_name text

)

add_new_customer_order(

name text,

number text,

email text,

address text,

city text,

state char(2),

zip char(5),

p_method varchar,

p_type varchar,

last_four char(4),

book_names text\[\],

quantities int\[\]

)

\*\*book_names must exist for this to complete

add_existing_customer_order(

name text,

book_names text\[\],

quantities int\[\]

)

\*\*name and book names must exist for this to complete

VIEWS:

authors_without_books:

(should be empty) but shows authors that exist without a referenced book

books_without_authors:

(should be empty) but shows books that exist without a referenced author

book_author_view:

pulls author names and book names to show every book and its author

customer_books:

shows customers, their ordered, and books they have ordered

customer_orders:

shows customers, with a more comprehensive list of books they have
ordered
