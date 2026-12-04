-- A tabela agendamento foi escolhida por ser a tabela principal do sistema de gerenciamento de banho e tosa, relacionando os animais aos serviços prestados.

-- criando a tabela logs
CREATE TABLE IF NOT EXISTS logs_agendamento (
    id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    data_alteracao TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    alteracao VARCHAR(10) NOT NULL
        CHECK (alteracao IN ('INSERT', 'UPDATE', 'DELETE')),
        
    -- antigos
    idagendamento_old INTEGER,
    idanimal_old INTEGER,
    idservico_old INTEGER,
    data_agendamento_old DATE,
    horario_old TIME,
    status_old VARCHAR(20),
    observacao_old VARCHAR(200),

	-- novos
    idagendamento_new INTEGER,
    idanimal_new INTEGER,
    idservico_new INTEGER,
    data_agendamento_new DATE,
    horario_new TIME,
    status_new VARCHAR(20),
    observacao_new VARCHAR(200)
);

-- criando a função
CREATE OR REPLACE FUNCTION gera_log_agendamento()
RETURNS TRIGGER AS
$$
BEGIN
    IF TG_OP = 'INSERT' THEN
        INSERT INTO logs_agendamento (
            alteracao,
            data_alteracao,
            idagendamento_new,
            idanimal_new,
            idservico_new,
            data_agendamento_new,
            horario_new,
            status_new,
            observacao_new
        ) VALUES (
            TG_OP,
            NOW(),
            NEW.idagendamento,
            NEW.idanimal,
            NEW.idservico,
            NEW.data_agendamento,
            NEW.horario,
            NEW.status,
            NEW.observacao
        );

        RAISE NOTICE 'Insert no log concluído com sucesso!';
        RETURN NEW;

    ELSIF TG_OP = 'UPDATE' THEN
        INSERT INTO logs_agendamento (
            alteracao,
            data_alteracao,
            idagendamento_old,
            idanimal_old,
            idservico_old,
            data_agendamento_old,
            horario_old,
            status_old,
            observacao_old,
            idagendamento_new,
            idanimal_new,
            idservico_new,
            data_agendamento_new,
            horario_new,
            status_new,
            observacao_new
        ) VALUES (
            TG_OP,
            NOW(),
            OLD.idagendamento,
            OLD.idanimal,
            OLD.idservico,
            OLD.data_agendamento,
            OLD.horario,
            OLD.status,
            OLD.observacao,
            NEW.idagendamento,
            NEW.idanimal,
            NEW.idservico,
            NEW.data_agendamento,
            NEW.horario,
            NEW.status,
            NEW.observacao
        );

        RAISE NOTICE 'Update no log concluído com sucesso!';
        RETURN NEW;

    ELSIF TG_OP = 'DELETE' THEN
        INSERT INTO logs_agendamento (
            alteracao,
            data_alteracao,
            idagendamento_old,
            idanimal_old,
            idservico_old,
            data_agendamento_old,
            horario_old,
            status_old,
            observacao_old
        ) VALUES (
            TG_OP,
            NOW(),
            OLD.idagendamento,
            OLD.idanimal,
            OLD.idservico,
            OLD.data_agendamento,
            OLD.horario,
            OLD.status,
            OLD.observacao
        );

        RAISE NOTICE 'Delete no log concluído com sucesso!';
        RETURN OLD;
    END IF;

    RETURN NULL;
END;
$$ LANGUAGE plpgsql;

-- criando a trigger
CREATE OR REPLACE TRIGGER tri_log_agendamento
AFTER INSERT OR UPDATE OR DELETE ON agendamento
FOR EACH ROW
EXECUTE FUNCTION gera_log_agendamento();

-- teste
INSERT INTO agendamento (
    idanimal,
    idservico,
    data_agendamento,
    horario,
    status,
    observacao
) VALUES (
    1,
    3,
    '2026-12-10',
    '09:00',
    'Agendado',
    'Teste de log'
);

UPDATE agendamento
SET horario = '10:30',
    status = 'Concluido'
WHERE observacao = 'Teste de log';

DELETE FROM agendamento
WHERE observacao = 'Teste de log';

SELECT * FROM logs_agendamento;


