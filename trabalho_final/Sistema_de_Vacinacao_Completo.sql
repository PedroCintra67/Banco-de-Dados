-- Resetando o ambiente (Evita erros ao rodar mais de uma vez)

USE master;
GO
IF DB_ID('VacinacaoDB') IS NOT NULL
BEGIN
    ALTER DATABASE VacinacaoDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE VacinacaoDB;
END
GO

-- Criação do Banco de Dados

CREATE DATABASE VacinacaoDB;
GO
USE VacinacaoDB;
GO

-- ITEM 1: Modelo de Dados na 3 FN

CREATE TABLE Pessoa (
    ID_Pessoa INT PRIMARY KEY IDENTITY(1,1),
    Nome VARCHAR(100) NOT NULL,
    CPF VARCHAR(11) UNIQUE NOT NULL
);

CREATE TABLE Paciente (
    ID_Paciente INT PRIMARY KEY IDENTITY(1,1),
    ID_Pessoa INT NOT NULL,
    FOREIGN KEY (ID_Pessoa) REFERENCES Pessoa(ID_Pessoa)
);

CREATE TABLE Vacinador (
    ID_Vacinador INT PRIMARY KEY IDENTITY(1,1),
    ID_Pessoa INT NOT NULL,
    COREN VARCHAR(20),
    FOREIGN KEY (ID_Pessoa) REFERENCES Pessoa(ID_Pessoa)
);

CREATE TABLE Fabricante (
    ID_Fabricante INT PRIMARY KEY IDENTITY(1,1),
    Nome VARCHAR(100) NOT NULL
);

-- Item 14 : Tabela Temporal (Temporal Table)
CREATE TABLE Vacina (
    ID_Vacina INT PRIMARY KEY IDENTITY(1,1),
    Nome VARCHAR(100) NOT NULL,
    Tipo VARCHAR(50),
    ID_Fabricante INT,
    ValidFrom DATETIME2 GENERATED ALWAYS AS ROW START NOT NULL DEFAULT SYSUTCDATETIME(),
    ValidTo DATETIME2 GENERATED ALWAYS AS ROW END NOT NULL DEFAULT CONVERT(DATETIME2, '99991231 23:59:59.9999999'),
    PERIOD FOR SYSTEM_TIME (ValidFrom, ValidTo),
    CONSTRAINT FK_Vacina_Fabricante FOREIGN KEY (ID_Fabricante) REFERENCES Fabricante(ID_Fabricante)
)
WITH (SYSTEM_VERSIONING = ON (HISTORY_TABLE = dbo.VacinaHistory));

-- Item 11 : Constraints (CHECK Quantidade <= 100)
CREATE TABLE Lote (
    ID_Lote INT PRIMARY KEY IDENTITY(1,1),
    ID_Vacina INT NOT NULL,
    Data_Validade DATE NOT NULL,
    Quantidade INT NOT NULL,
    CONSTRAINT CHK_Quantidade CHECK (Quantidade <= 100),
    FOREIGN KEY (ID_Vacina) REFERENCES Vacina(ID_Vacina)
);

CREATE TABLE Vacinacao (
    ID_Vacinacao INT PRIMARY KEY IDENTITY(1,1),
    ID_Paciente INT NOT NULL,
    ID_Lote INT NOT NULL,
    ID_Vacinador INT NOT NULL,
    Data_Vacinacao DATETIME, -- Será preenchido por Trigger (Item 8)
    FOREIGN KEY (ID_Paciente) REFERENCES Paciente(ID_Paciente),
    FOREIGN KEY (ID_Lote) REFERENCES Lote(ID_Lote),
    FOREIGN KEY (ID_Vacinador) REFERENCES Vacinador(ID_Vacinador)
);
GO

-- ITEM 2: Importação/Exportação de Dados

-- Inserindo Pessoas
INSERT INTO Pessoa (Nome, CPF) VALUES 
('João Silva', '83719462510'),
('Maria Oliveira', '39281746501'),
('Carlos Souza', '50192837465'),
('Ana Costa', '18273645091'),
('Pedro Santos', '74658192037'),
('Enfermeira Rosa', '29384756102'),
('Enfermeiro Marcos', '58473629108'),
('Lucas Mendes', '10293847561'),
('Juliana Lima', '91827364501'),
('Roberto Almeida', '47586910234'),
('Fernanda Rocha', '61728394051'),
('Diego Carvalho', '30495867123'),
('Amanda Batista', '85940312746'),
('Bruno Moreira', '21304958674'),
('Camila Ribeiro', '59687102345'),
('Enfermeiro Paulo', '73829104562'),
('Rafael Pereira', '40596871234'),
('Patricia Gomes', '95847362018'),
('Thiago Martins', '12837465091'),
('Leticia Fernandes', '68475920134'),
('Gabriel Barbosa', '34958671029'),
('Beatriz Ferreira', '81920374651'),
('Rodrigo Alves', '26374859102'),
('Vanessa Castro', '70192837465'),
('Marcelo Ribeiro', '48596012374'),
('Mariana Dias', '91028374651'),
('Leonardo Cavalcanti', '56473829105'),
('Renata Nogueira', '19283746502'),
('Gustavo Barros', '83746501928'),
('Carolina Azevedo', '46573829102');

-- Inserindo Pacientes
INSERT INTO Paciente (ID_Pessoa) VALUES 
(1), (2), (3), (4), (6), (8), (9), (10), (11), (12), (13), (14), (15),
(17), (18), (19), (20), (21), (22), (23), (24), (25), (26), (27), (28), (29), (30);

-- Inserindo Vacinadores
INSERT INTO Vacinador (ID_Pessoa, COREN) VALUES 
(6, 'CR123'), (7, 'CR124'), (16, 'CR125'), (5, 'CR126'), (9, 'CR127');

-- Inserindo Fabricantes
INSERT INTO Fabricante (Nome) VALUES 
('Pfizer'), ('AstraZeneca'), ('CoronaVac'), ('Janssen'), ('Moderna'),
('Butantan'), ('Fiocruz'), ('Sanofi Pasteur');

-- Inserindo Vacinas
INSERT INTO Vacina (Nome, Tipo, ID_Fabricante) VALUES 
('Comirnaty', 'mRNA', 1),
('Vaxzevria', 'Vetor Viral', 2),
('Coronavac', 'Vírus Inativado', 3),
('Janssen COVID-19', 'Vetor Viral', 4),
('Spikevax', 'mRNA', 5),
('ButanVac', 'Vírus Inativado', 6),
('Fiocruz Covid', 'Vetor Viral', 7),
('VidPrevtyn', 'Proteína Recombinante', 8);

-- Inserindo Lotes
INSERT INTO Lote (ID_Vacina, Data_Validade, Quantidade) VALUES 
(1, '20230101', 50), -- Vencido
(2, DATEADD(day, 30, GETDATE()), 60), -- Vence em 30 dias
(3, DATEADD(day, -30, GETDATE()), 40), -- Vencido há 30 dias
(4, '20251231', 80), -- Valido
(5, '20250630', 90), -- Valido
(6, '20261231', 100), -- Valido
(7, '20240101', 30), -- Vencido
(8, '20270101', 100); -- Valido
GO

-- ITEM 8: Triggers

CREATE TRIGGER TRG_AtualizaDataVacinacao
ON Vacinacao
AFTER INSERT
AS
BEGIN
    UPDATE V
    SET Data_Vacinacao = GETDATE()
    FROM Vacinacao V
    INNER JOIN inserted I ON V.ID_Vacinacao = I.ID_Vacinacao
    WHERE I.Data_Vacinacao IS NULL;
END;
GO

-- Inserções de Vacinações para ativar a trigger e cumprir os casos de teste
INSERT INTO Vacinacao (ID_Paciente, ID_Lote, ID_Vacinador) VALUES 
(1, 1, 1), (1, 2, 1), (1, 3, 2), (1, 4, 2), (1, 5, 1), (1, 6, 3), (1, 7, 3), (1, 8, 3); 
INSERT INTO Vacinacao (ID_Paciente, ID_Lote, ID_Vacinador) VALUES 
(2, 1, 1), (3, 4, 2), (5, 3, 1), 
(6, 6, 3), (7, 6, 3), (8, 6, 3), (9, 7, 2), (10, 8, 1),
(11, 4, 1), (12, 5, 2), (13, 2, 3), (2, 8, 1), (3, 7, 2),
(8, 1, 1), (9, 2, 2), (10, 3, 3), (11, 5, 1), (12, 4, 2),
(14, 1, 1), (15, 2, 2), (16, 3, 3), (17, 4, 1), (18, 5, 2),
(19, 6, 3), (20, 7, 1), (21, 8, 2), (22, 1, 3), (23, 2, 1),
(24, 3, 2), (25, 4, 3), (26, 5, 1), (27, 6, 2), (14, 8, 1),
(17, 7, 2), (20, 5, 3), (23, 4, 1), (26, 2, 2);

-- Print: Tabelas e Cardinalidades (Fim do Item 2)
SELECT t.name AS NomeTabela, p.rows AS Cardinalidade
FROM sys.tables t INNER JOIN sys.partitions p ON t.object_id = p.object_id
WHERE t.is_ms_shipped = 0 AND p.index_id IN (0, 1) ORDER BY p.rows DESC;
GO

-- ITEM 3: Suporte a Sub-selects usando NOT EXISTS

SELECT P.Nome AS PacienteTomouTodas
FROM Paciente Pac
INNER JOIN Pessoa P ON Pac.ID_Pessoa = P.ID_Pessoa
WHERE NOT EXISTS (
    SELECT F.ID_Fabricante FROM Fabricante F
    WHERE NOT EXISTS (
        SELECT 1 FROM Vacinacao V
        INNER JOIN Lote L ON V.ID_Lote = L.ID_Lote
        INNER JOIN Vacina Vac ON L.ID_Vacina = Vac.ID_Vacina
        WHERE V.ID_Paciente = Pac.ID_Paciente AND Vac.ID_Fabricante = F.ID_Fabricante
    )
);
GO

-- ITEM 4: Transações

BEGIN TRAN
    UPDATE Lote SET Quantidade = 50 WHERE ID_Lote = 4;
COMMIT TRAN;
SELECT Quantidade AS QtdAposCommit_Item4 FROM Lote WHERE ID_Lote = 4;

BEGIN TRAN
    UPDATE Lote SET Quantidade = 20 WHERE ID_Lote = 4;
ROLLBACK TRAN;
SELECT Quantidade AS QtdAposRollback_Item4 FROM Lote WHERE ID_Lote = 4;
GO

-- ITEM 5: Suporte de Chave estrangeira
BEGIN TRY
    INSERT INTO Vacina (Nome, Tipo, ID_Fabricante) VALUES ('Vacina Falsa', 'Teste', 999);
END TRY
BEGIN CATCH
    SELECT ERROR_MESSAGE() AS MensagemErroFK_Item5;
END CATCH;
GO

-- ITEM 6: Views

CREATE VIEW VW_LotesVencidos AS
SELECT L.ID_Lote, V.Nome AS NomeVacina, L.Data_Validade, L.Quantidade
FROM Lote L INNER JOIN Vacina V ON L.ID_Vacina = V.ID_Vacina
WHERE L.Data_Validade < GETDATE();
GO
SELECT * FROM VW_LotesVencidos;
GO

-- ITEM 7: Stored procedures

CREATE PROCEDURE SP_PacientesVacinaVencida
AS
BEGIN
    SELECT Pes.Nome AS Paciente, F.Nome AS Fabricante, L.ID_Lote AS CodigoLote, L.Data_Validade
    FROM Vacinacao V
    INNER JOIN Paciente P ON V.ID_Paciente = P.ID_Paciente
    INNER JOIN Pessoa Pes ON P.ID_Pessoa = Pes.ID_Pessoa
    INNER JOIN Lote L ON V.ID_Lote = L.ID_Lote
    INNER JOIN Vacina Vac ON L.ID_Vacina = Vac.ID_Vacina
    INNER JOIN Fabricante F ON Vac.ID_Fabricante = F.ID_Fabricante
    WHERE L.Data_Validade < V.Data_Vacinacao;
END;
GO
EXEC SP_PacientesVacinaVencida;
GO

-- ITEM 9: Unions

SELECT ID_Lote, Data_Validade, 'Vence em 30 dias' AS Status FROM Lote
WHERE CAST(Data_Validade AS DATE) = CAST(DATEADD(day, 30, GETDATE()) AS DATE)
UNION
SELECT ID_Lote, Data_Validade, 'Venceu há 30 dias' AS Status FROM Lote
WHERE CAST(Data_Validade AS DATE) = CAST(DATEADD(day, -30, GETDATE()) AS DATE);
GO

-- ITEM 10: Full joins

INSERT INTO Fabricante (Nome) VALUES ('Fabricante Sem Vacina');
INSERT INTO Vacina (Nome, Tipo, ID_Fabricante) VALUES ('Vacina Sem Fabricante', 'Desconhecido', NULL);

SELECT F.Nome AS NomeFabricante, V.Nome AS NomeVacina
FROM Fabricante F FULL JOIN Vacina V ON F.ID_Fabricante = V.ID_Fabricante;
GO

-- ITEM 11: Constraints (Demonstrar violação do CHECK)

BEGIN TRY
    INSERT INTO Lote (ID_Vacina, Data_Validade, Quantidade) VALUES (1, '20260101', 150);
END TRY
BEGIN CATCH
    SELECT ERROR_MESSAGE() AS MensagemErroConstraint_Item11;
END CATCH;
GO

-- ITEM 12: Tabela Temporaria

DROP TABLE IF EXISTS ##TempFabricantesGlobal;
SELECT * INTO ##TempFabricantesGlobal FROM Fabricante;
SELECT * FROM ##TempFabricantesGlobal;
GO

-- ITEM 13: Cursors

DROP TABLE IF EXISTS #TempCursorA;
CREATE TABLE #TempCursorA (Data DATE, Paciente VARCHAR(100), Lote INT, Fabricante VARCHAR(100));

BEGIN
    DECLARE @Data DATE, @Paciente VARCHAR(100), @Lote INT, @Fabricante VARCHAR(100);
    DECLARE cur_vacinacoes CURSOR LOCAL FOR
    SELECT V.Data_Vacinacao, Pes.Nome, L.ID_Lote, F.Nome
    FROM Vacinacao V
    INNER JOIN Paciente P ON V.ID_Paciente = P.ID_Paciente
    INNER JOIN Pessoa Pes ON P.ID_Pessoa = Pes.ID_Pessoa
    INNER JOIN Lote L ON V.ID_Lote = L.ID_Lote
    INNER JOIN Vacina Vac ON L.ID_Vacina = Vac.ID_Vacina
    INNER JOIN Fabricante F ON Vac.ID_Fabricante = F.ID_Fabricante;

    OPEN cur_vacinacoes; FETCH NEXT FROM cur_vacinacoes INTO @Data, @Paciente, @Lote, @Fabricante;
    WHILE @@FETCH_STATUS = 0
    BEGIN
        INSERT INTO #TempCursorA VALUES (@Data, @Paciente, @Lote, @Fabricante);
        FETCH NEXT FROM cur_vacinacoes INTO @Data, @Paciente, @Lote, @Fabricante;
    END;
    CLOSE cur_vacinacoes; DEALLOCATE cur_vacinacoes;
END;

SELECT * FROM #TempCursorA; 
GO

-- Cursores (2)
DROP TABLE IF EXISTS #TempCursorB;
CREATE TABLE #TempCursorB (Vacinador VARCHAR(100), Tipo VARCHAR(50), Fabricante VARCHAR(100), Validade DATE);

BEGIN
    DECLARE @Vacinador_Nome VARCHAR(100), @Tipo VARCHAR(50), @FabNome VARCHAR(100), @Validade DATE;
    DECLARE cur_vacinadores_vacinados CURSOR LOCAL FOR
    SELECT Pes.Nome, Vac.Tipo, F.Nome, L.Data_Validade
    FROM Vacinador Vdr
    INNER JOIN Pessoa Pes ON Vdr.ID_Pessoa = Pes.ID_Pessoa
    INNER JOIN Paciente P ON Pes.ID_Pessoa = P.ID_Pessoa
    INNER JOIN Vacinacao V ON P.ID_Paciente = V.ID_Paciente
    INNER JOIN Lote L ON V.ID_Lote = L.ID_Lote
    INNER JOIN Vacina Vac ON L.ID_Vacina = Vac.ID_Vacina
    INNER JOIN Fabricante F ON Vac.ID_Fabricante = F.ID_Fabricante;

    OPEN cur_vacinadores_vacinados; FETCH NEXT FROM cur_vacinadores_vacinados INTO @Vacinador_Nome, @Tipo, @FabNome, @Validade;
    WHILE @@FETCH_STATUS = 0
    BEGIN
        INSERT INTO #TempCursorB VALUES (@Vacinador_Nome, @Tipo, @FabNome, @Validade);
        FETCH NEXT FROM cur_vacinadores_vacinados INTO @Vacinador_Nome, @Tipo, @FabNome, @Validade;
    END;
    CLOSE cur_vacinadores_vacinados; DEALLOCATE cur_vacinadores_vacinados;
END;

SELECT * FROM #TempCursorB; 
GO

-- ITEM 14: Tabela Temporal

UPDATE Vacina SET Tipo = 'Vetor Viral Modificado' WHERE ID_Vacina = 2;
WAITFOR DELAY '00:00:02';
UPDATE Vacina SET Tipo = 'Vetor Viral Avançado' WHERE ID_Vacina = 2;

SELECT ID_Vacina, Nome, Tipo, ValidFrom, ValidTo 
FROM Vacina FOR SYSTEM_TIME ALL 
WHERE ID_Vacina = 2 ORDER BY ValidFrom;
GO
