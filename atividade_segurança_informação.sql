CREATE ROLE role_analista_ti;

GRANT SELECT ON Funcionarios TO role_analista_ti;

CREATE TABLE auditoria_clientes (
    id_auditoria SERIAL PRIMARY KEY,
    id_cliente INT,
    usuario VARCHAR(100) DEFAULT CURRENT_USER,
    acao VARCHAR(20),
    data_hora TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE ROLE role_suporte;

GRANT SELECT ON Pedidos TO role_suporte;

GRANT role_suporte TO suporte_1;

CREATE TABLE auditoria_valores_vendas (
    id_auditoria SERIAL PRIMARY KEY,
    id_venda INT,
    id_cliente INT,
    valor_venda_anterior DECIMAL(10,2),
    valor_venda_novo DECIMAL(10,2),
    data_hora TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE OR REPLACE FUNCTION trg_audita_valor_venda()
RETURNS TRIGGER AS $$
BEGIN

    IF OLD.valor_venda IS DISTINCT FROM NEW.valor_venda THEN
        INSERT INTO auditoria_valores_vendas (id_venda, id_cliente, valor_venda_anterior, valor_venda_novo)
        VALUES (OLD.id_venda, OLD.id_cliente, OLD.valor_venda, NEW.valor_venda);
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_auditoria_vendas
AFTER UPDATE ON Vendas
FOR EACH ROW
EXECUTE FUNCTION trg_audita_valor_venda();

SELECT 
    id_cliente,
    SUM(valor_venda) AS valor_total_vendas
FROM 
    Vendas
GROUP BY 
    id_cliente
HAVING 
    SUM(valor_venda) > 100;

CREATE TABLE auditoria_geral_vendas (
    id_auditoria SERIAL PRIMARY KEY,
    usuario VARCHAR(100) DEFAULT CURRENT_USER,
    data_alteracao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    tipo_acao VARCHAR(10) 
);

CREATE OR REPLACE FUNCTION trg_audita_geral_vendas()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO auditoria_geral_vendas (tipo_acao)
    VALUES (TG_OP);
    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trigger_geral_vendas
AFTER INSERT OR UPDATE OR DELETE ON Vendas
FOR EACH STATEMENT
EXECUTE FUNCTION trg_audita_geral_vendas();

