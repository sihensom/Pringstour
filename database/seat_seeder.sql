-- ============================================
-- SEAT DATA GENERATOR
-- Generates seats for all flights in the database
-- Business class: Rows 1-3 (seats A-D, 4 per row = 12 seats)
-- Economy class: Remaining rows (seats A-F, 6 per row)
-- ============================================

-- Create procedure to generate seats for a flight
DELIMITER $$

CREATE PROCEDURE generate_seats_for_flight(
  IN p_flight_id INT,
  IN p_total_seats INT,
  IN p_occupied_percentage DECIMAL(5,2)
)
BEGIN
  DECLARE v_row INT DEFAULT 1;
  DECLARE v_seat_letter CHAR(1);
  DECLARE v_seat_number VARCHAR(5);
  DECLARE v_seat_class VARCHAR(20);
  DECLARE v_total_generated INT DEFAULT 0;
  DECLARE v_is_occupied BOOLEAN;
  DECLARE v_occupied_count INT DEFAULT 0;
  DECLARE v_target_occupied INT;
  
  -- Calculate how many seats should be occupied
  SET v_target_occupied = FLOOR(p_total_seats * (p_occupied_percentage / 100));
  
  -- Generate seats
  WHILE v_total_generated < p_total_seats DO
    -- Determine seat class
    IF v_row <= 3 THEN
      SET v_seat_class = 'Business';
      -- Business class: A, B, C, D (4 seats per row)
      SET v_seat_letter = CASE (v_total_generated % 4)
        WHEN 0 THEN 'A'
        WHEN 1 THEN 'B'
        WHEN 2 THEN 'C'
        ELSE 'D'
      END;
    ELSE
      SET v_seat_class = 'Economy';
      -- Economy class: A, B, C, D, E, F (6 seats per row)
      SET v_seat_letter = CASE (v_total_generated % 6)
        WHEN 0 THEN 'A'
        WHEN 1 THEN 'B'
        WHEN 2 THEN 'C'
        WHEN 3 THEN 'D'
        WHEN 4 THEN 'E'
        ELSE 'F'
      END;
    END IF;
    
    SET v_seat_number = CONCAT(v_row, v_seat_letter);
    
    -- Randomly mark some seats as occupied (simulate realistic booking)
    IF v_occupied_count < v_target_occupied AND RAND() < p_occupied_percentage / 100 THEN
      SET v_is_occupied = TRUE;
      SET v_occupied_count = v_occupied_count + 1;
    ELSE
      SET v_is_occupied = FALSE;
    END IF;
    
    -- Insert seat
    INSERT INTO seats (flight_id, seat_number, seat_class, is_occupied)
    VALUES (p_flight_id, v_seat_number, v_seat_class, v_is_occupied);
    
    SET v_total_generated = v_total_generated + 1;
    
    -- Move to next row when appropriate
    IF v_seat_class = 'Business' AND (v_total_generated % 4 = 0) THEN
      SET v_row = v_row + 1;
    ELSEIF v_seat_class = 'Economy' AND (v_total_generated % 6 = 0) THEN
      SET v_row = v_row + 1;
    END IF;
  END WHILE;
  
END$$

DELIMITER ;

-- ============================================
-- EXECUTE SEAT GENERATION FOR ALL FLIGHTS
-- Each flight has different occupancy rates for realism
-- ============================================

-- Realistic occupancy percentages (30-70% booked)
CALL generate_seats_for_flight(1, 180, 35.0);  -- GA-401: 35% booked
CALL generate_seats_for_flight(2, 150, 42.0);  -- JT-920: 42% booked
CALL generate_seats_for_flight(3, 150, 57.0);  -- QG-754: 57% booked
CALL generate_seats_for_flight(4, 180, 19.0);  -- ID-6230: 19% booked
CALL generate_seats_for_flight(5, 180, 46.0);  -- GA-402: 46% booked
CALL generate_seats_for_flight(6, 150, 25.0);  -- JT-921: 25% booked
CALL generate_seats_for_flight(7, 150, 48.0);  -- QG-755: 48% booked
CALL generate_seats_for_flight(8, 180, 13.0);  -- GA-310: 13% booked
CALL generate_seats_for_flight(9, 150, 41.0);  -- JT-720: 41% booked
CALL generate_seats_for_flight(10, 150, 72.0); -- QG-630: 72% booked (popular)
CALL generate_seats_for_flight(11, 180, 7.0);  -- ID-6120: 7% booked
CALL generate_seats_for_flight(12, 180, 26.0); -- GA-311: 26% booked
CALL generate_seats_for_flight(13, 150, 35.0); -- JT-721: 35% booked
CALL generate_seats_for_flight(14, 150, 59.0); -- QG-631: 59% booked
CALL generate_seats_for_flight(15, 150, 32.0); -- GA-210: 32% booked
CALL generate_seats_for_flight(16, 150, 51.0); -- JT-620: 51% booked
CALL generate_seats_for_flight(17, 150, 63.0); -- QG-520: 63% booked
CALL generate_seats_for_flight(18, 150, 15.0); -- ID-6010: 15% booked
CALL generate_seats_for_flight(19, 150, 41.0); -- GA-211: 41% booked
CALL generate_seats_for_flight(20, 150, 24.0); -- JT-621: 24% booked
CALL generate_seats_for_flight(21, 150, 55.0); -- QG-521: 55% booked
CALL generate_seats_for_flight(22, 180, 21.0); -- GA-140: 21% booked
CALL generate_seats_for_flight(23, 150, 39.0); -- JT-360: 39% booked
CALL generate_seats_for_flight(24, 150, 48.0); -- QG-270: 48% booked
CALL generate_seats_for_flight(25, 180, 8.0);  -- ID-6500: 8% booked
CALL generate_seats_for_flight(26, 180, 33.0); -- GA-141: 33% booked
CALL generate_seats_for_flight(27, 150, 43.0); -- JT-361: 43% booked
CALL generate_seats_for_flight(28, 150, 31.0); -- QG-271: 31% booked
CALL generate_seats_for_flight(29, 200, 21.0); -- GA-610: 21% booked
CALL generate_seats_for_flight(30, 150, 37.0); -- JT-890: 37% booked
CALL generate_seats_for_flight(31, 150, 53.0); -- QG-810: 53% booked
CALL generate_seats_for_flight(32, 180, 18.0); -- ID-6720: 18% booked
CALL generate_seats_for_flight(33, 200, 32.0); -- GA-611: 32% booked
CALL generate_seats_for_flight(34, 150, 28.0); -- JT-891: 28% booked
CALL generate_seats_for_flight(35, 150, 45.0); -- QG-811: 45% booked
CALL generate_seats_for_flight(36, 150, 21.0); -- GA-340: 21% booked
CALL generate_seats_for_flight(37, 150, 49.0); -- JT-750: 49% booked
CALL generate_seats_for_flight(38, 150, 65.0); -- QG-670: 65% booked
CALL generate_seats_for_flight(39, 150, 35.0); -- GA-341: 35% booked
CALL generate_seats_for_flight(40, 150, 18.0); -- JT-751: 18% booked
CALL generate_seats_for_flight(41, 150, 41.0); -- QG-671: 41% booked
CALL generate_seats_for_flight(42, 150, 27.0); -- QG-110: 27% booked
CALL generate_seats_for_flight(43, 150, 55.0); -- JT-210: 55% booked
CALL generate_seats_for_flight(44, 150, 11.0); -- ID-6820: 11% booked
CALL generate_seats_for_flight(45, 150, 39.0); -- QG-111: 39% booked
CALL generate_seats_for_flight(46, 150, 32.0); -- JT-211: 32% booked
CALL generate_seats_for_flight(47, 200, 14.0); -- GA-403: 14% booked
CALL generate_seats_for_flight(48, 150, 37.0); -- JT-922: 37% booked
CALL generate_seats_for_flight(49, 180, 16.0); -- ID-6231: 16% booked
CALL generate_seats_for_flight(50, 200, 18.0); -- GA-404: 18% booked
CALL generate_seats_for_flight(51, 150, 29.0); -- JT-923: 29% booked
CALL generate_seats_for_flight(52, 200, 10.0); -- GA-710: 10% booked
CALL generate_seats_for_flight(53, 150, 19.0); -- JT-995: 19% booked
CALL generate_seats_for_flight(54, 200, 26.0); -- GA-711: 26% booked
CALL generate_seats_for_flight(55, 150, 36.0); -- JT-996: 36% booked
CALL generate_seats_for_flight(56, 180, 12.0); -- GA-550: 12% booked
CALL generate_seats_for_flight(57, 150, 45.0); -- QG-456: 45% booked
CALL generate_seats_for_flight(58, 180, 7.0);  -- ID-7100: 7% booked

-- Clean up procedure
DROP PROCEDURE IF EXISTS generate_seats_for_flight;

-- ============================================
-- VERIFICATION QUERIES
-- ============================================

-- Check total seats generated
SELECT 
  f.id,
  f.flight_number,
  f.airline,
  f.total_seats,
  COUNT(s.id) as generated_seats,
  SUM(CASE WHEN s.is_occupied = TRUE THEN 1 ELSE 0 END) as occupied_seats,
  f.available_seats,
  CONCAT(ROUND((SUM(CASE WHEN s.is_occupied = TRUE THEN 1 ELSE 0 END) / f.total_seats * 100), 1), '%') as occupancy_rate
FROM flights f
LEFT JOIN seats s ON f.id = s.flight_id
GROUP BY f.id, f.flight_number, f.airline, f.total_seats, f.available_seats
ORDER BY f.id;

-- ============================================
-- END OF SEAT SEEDER
-- ============================================
