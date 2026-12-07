-- 999_fuego.sql
-- Prueba de fuego: debe fallar para confirmar que db.yml detiene el PR.

begin;

select plan(1);

select ok(false, 'prueba de fuego: pgTAP roto a propósito');

select * from finish();

rollback;
