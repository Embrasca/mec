-- =====================================================================
-- Exclusão definitiva de evento, só pela administração da plataforma.
-- O papel mec_app não tem DELETE em eventos (nem nas tabelas que só aceitam
-- inclusão); esta função roda como dono, confere a administração e apaga o
-- evento. Tudo o que pertence a ele sai junto pelas chaves "on delete
-- cascade"; a trilha de auditoria fica, com evento_id nulo.
-- =====================================================================

create or replace function app.excluir_evento(eid uuid) returns boolean
language plpgsql volatile security definer set search_path = public, pg_temp as $$
begin
  if not app.eh_admin() then
    raise exception 'Só a administração da plataforma pode excluir eventos.'
      using errcode = 'insufficient_privilege';
  end if;
  delete from eventos where id = eid;
  return found;
end $$;

revoke all on function app.excluir_evento(uuid) from public;
grant execute on function app.excluir_evento(uuid) to mec_app;
