CREATE TABLE customers (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100),
    credit_limit NUMERIC(15, 2)
);

CREATE TABLE orders (
    id SERIAL PRIMARY KEY,
    customer_id INT REFERENCES customers(id),
    order_amount NUMERIC(15, 2)
);

CREATE OR REPLACE FUNCTION check_credit_limit()
RETURNS TRIGGER AS $$
DECLARE
    v_total_spent NUMERIC(15, 2);
    v_limit NUMERIC(15, 2);
BEGIN
    SELECT credit_limit INTO v_limit 
    FROM customers 
    WHERE id = NEW.customer_id;

    SELECT COALESCE(SUM(order_amount), 0) INTO v_total_spent 
    FROM orders 
    WHERE customer_id = NEW.customer_id;

    IF (v_total_spent + NEW.order_amount) > v_limit THEN
		raise exception 'Giao dịch bị từ chối! Tổng chi tiêu vượt quá hạn mức tín dụng';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_check_credit
BEFORE INSERT ON orders
FOR EACH ROW
EXECUTE FUNCTION check_credit_limit();

INSERT INTO customers (name, credit_limit) VALUES ('Nguyễn Văn A', 10000000); -- Hạn mức 10 triệu


INSERT INTO orders (customer_id, order_amount) VALUES (1, 4000000);


INSERT INTO orders (customer_id, order_amount) VALUES (1, 5000000);


SELECT * FROM orders;


INSERT INTO orders (customer_id, order_amount) VALUES (1, 2000000);