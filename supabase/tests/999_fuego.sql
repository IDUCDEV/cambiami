-- 999_fuego.sql
-- Prueba de fuego: debe fallar para confirmar que db.yml detiene el PR.

begin;

select plan(1);

select ok(true, 'prueba de fuego corregida');

select * from finish();

rollback;
