-- SQL to create `layanan` table. Run in your MySQL/MariaDB database.
CREATE TABLE IF NOT EXISTS `layanan` (
  `id` INT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  `laundry_id` INT UNSIGNED NOT NULL,
  `nama_layanan` VARCHAR(255) NOT NULL,
  `harga` INT DEFAULT 0,
  `deskripsi` TEXT NULL,
  `created_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  INDEX (`laundry_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Optional: add FK if you have a `laundry` table
-- ALTER TABLE `layanan` ADD CONSTRAINT fk_laundry FOREIGN KEY (laundry_id) REFERENCES laundry(id) ON DELETE CASCADE;
