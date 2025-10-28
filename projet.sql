DROP SCHEMA IF EXISTS ecole CASCADE;

CREATE SCHEMA ecole

--création des tables
CREATE TABLE ecole.entreprises(
    id_entreprise char(3) PRIMARY KEY,
    nom varchar(20) NOT NULL,
    adresse varchar(80) NOT NULL,
    adresse_mail varchar(30) NOT NULL unique,
    mdp varchar(150) NOT NULL);

CREATE TABLE ecole.mots_cles(
    id_mot SERIAL PRIMARY KEY,
    mot varchar(10) NOT NULL unique);

CREATE TABLE ecole.etudiants(
    id_etudiant SERIAL PRIMARY KEY,
    nom varchar(20) NOT NULL,
    prenom varchar(20) NOT NULL,
    adresse_mail varchar(30) NOT NULL unique,
    semestre char(2) NOT NULL CHECK (semestre = 'Q1' OR semestre = 'Q2'),
    mdp varchar(150) NOT NULL,
    nb_candidatures INTEGER NOT NULL DEFAULT 0);

CREATE TABLE ecole.offres_stages(
    id_offre SERIAL PRIMARY KEY,
    semestre char(2) NOT NULL CHECK (semestre = 'Q1' OR semestre = 'Q2'),
    code varchar(5) NOT NULL unique,
    entreprise char(3) NOT NULL REFERENCES ecole.entreprises(id_entreprise),
    description varchar(50) NOT NULL,
    etat varchar(11) NOT NULL CHECK ( etat = 'non validée' OR etat = 'validée' OR etat = 'attribuée' OR etat = 'annulée') DEFAULT 'non validée',
    mot_cle_1 INTEGER NULL REFERENCES ecole.mots_cles(id_mot),
    mot_cle_2 INTEGER NULL REFERENCES ecole.mots_cles(id_mot),
    mot_cle_3 INTEGER NULL REFERENCES ecole.mots_cles(id_mot));

CREATE TABLE ecole.candidatures(
    id_candidature SERIAL PRIMARY KEY,
    etudiant INTEGER NOT NULL REFERENCES ecole.etudiants(id_etudiant),
    offre_stage INTEGER NOT NULL REFERENCES ecole.offres_stages(id_offre),
    motivation varchar(100) NOT NULL,
    etat varchar(10) NOT NULL CHECK ( etat = 'en attente' OR etat = 'acceptée' OR etat = 'refusée' OR etat = 'annulée')DEFAULT 'en attente');

--insertion des données dans la DB pour la démo

-- INSERT INTO ecole.entreprises VALUES ('VIN', 'VINCI', 'Pl. de l''Alma 3, 1200 Woluwe-Saint-Lambert', 'vinci@vinci.be', '$2a$10$J2iPruowq//TZrAf0dO12.3wCvOhAfWHW5JoR3DOQEpAvO43EN1bO');
-- INSERT INTO ecole.mots_cles VALUES (default, 'Java');
-- INSERT INTO ecole.mots_cles VALUES (default, 'Web');
-- INSERT INTO ecole.mots_cles VALUES (default, 'Python');
-- INSERT INTO ecole.etudiants VALUES (default, 'De', 'Jean', 'j.d@student.vinci.be', 'Q2', '$2a$10$9vlun9gXdJd6Fm7lbjsQGOESPVznLbxuqtQPissJn/VZffyYO23rq', default);
-- INSERT INTO ecole.etudiants values (default,'Du','Marc','m.d@student.vinci.be','Q1', '$2a$10$mlhAaSxm9LmVCEwH/hJGROlTx2VcyIS8/gv3J4Tr8/mtdRAT6sN6u', default);
-- INSERT INTO ecole.offres_stages VALUES (default, 'Q2','VIN1', 'VIN', 'stage SAP', 'validée', null, null, NULL);
-- INSERT INTO ecole.offres_stages values (default,'Q2','VIN2','VIN','stage BI','validée',2,null,null);
-- INSERT INTO ecole.offres_stages values (default,'Q2','VIN3','VIN','stage Unity',default,1, null,null);
-- INSERT INTO ecole.offres_stages values (default,'Q2','VIN4','VIN','stage IA','validée',null, null ,null);
-- INSERT INTO ecole.offres_stages values (default,'Q1','VIN5','VIN',' stage mobile','validée',1,null,null);
-- INSERT INTO ecole.entreprises VALUES ('ULB','Entreprise ULB', 'Av. Franklin Roosevelt 50, 1050 Bruxelles', '@ulb.be', '$2a$10$TbuF3ShXd67ZTRzy6p.mduHX1aiBVFKJcCWyNa4dqPZXcH80BhBxG');
-- INSERT INTO ecole.offres_stages VALUES (default, 'Q2', 'ULB1', 'ULB', ' stage javascript ', 'validée', null, null, null);


-- autorisations accès à dbkylecansse

--GRANT CONNECT ON DATABASE dbkylecansse TO lioneljanssens;
--GRANT USAGE ON SCHEMA ecole TO lioneljanssens;
--GRANT SELECT ON ALL TABLES IN SCHEMA ecole TO lioneljanssens;
--GRANT INSERT ON ALL TABLES IN SCHEMA ecole TO lioneljanssens;
--GRANT UPDATE ON ALL TABLES IN SCHEMA ecole TO lioneljanssens;

--GRANT CONNECT ON DATABASE dbkylecansse TO alexiscattaruzza;
--GRANT USAGE ON SCHEMA ecole TO alexiscattaruzza;
--GRANT SELECT ON ALL TABLES IN SCHEMA ecole TO alexiscattaruzza;
--GRANT INSERT ON ALL TABLES IN SCHEMA ecole TO alexiscattaruzza;
--GRANT UPDATE ON ALL TABLES IN SCHEMA ecole TO alexiscattaruzza;

--REVOKE CONNECT ON DATABASE dbkylecansse FROM alexiscattaruzza;
--REVOKE USAGE ON SCHEMA ecole FROM alexiscattaruzza;
--REVOKE SELECT ON ALL TABLES IN SCHEMA ecole FROM alexiscattaruzza;
--REVOKE INSERT ON ecole.mots_cles FROM alexiscattaruzza;

-- Partie Kyle Cansse

--fonction inserer etudiant application Professeur
CREATE OR REPLACE FUNCTION ecole.insererEtudiant(nomEt varchar(20), prenomEt varchar(20), adresse_mailEt varchar(30), semestreEt varchar(2), mdpEt varchar(50)) RETURNS void AS $$
DECLARE
    id_etudiant INTEGER;
BEGIN
    IF (right(adresse_mailEt,17) <> '@student.vinci.be') THEN RAISE data_exception; END IF;
    INSERT INTO ecole.etudiants (nom, prenom, adresse_mail, semestre, mdp) VALUES (nomEt, prenomEt, adresse_mailEt, semestreEt, mdpEt);
    SELECT e.id_etudiant FROM ecole.etudiants e WHERE e.adresse_mail = adresse_mailEt INTO id_etudiant;

END;
$$ LANGUAGE plpgsql;

--fonction inserer entreprise application Professeur
CREATE OR REPLACE FUNCTION ecole.insererEntreprise(identifiant char(3), nomEnt varchar(20), adresseEnt varchar(80), adresse_mailEnt varchar(30), mdpEnt varchar(50)) RETURNS void AS $$
BEGIN
    INSERT INTO ecole.entreprises VALUES (identifiant, nomEnt, adresseEnt, adresse_mailEnt, mdpEnt);
END;
$$ LANGUAGE plpgsql;


--fonction valide stage application Professeur
CREATE OR REPLACE FUNCTION ecole.valider(id_stage char(5)) RETURNS void as $$
BEGIN
    IF(ecole.offres_stages.etat = 'validée' ) THEN RAISE data_exception; END IF;
    IF(ecole.offres_stages.etat = 'attribuée') THEN RAISE data_exception; END IF;
    UPDATE ecole.offres_stages SET etat = 'validée' WHERE code = id_stage;
END;
$$ LANGUAGE plpgsql;


-- partie Alexis Cattaruzza

-- fonction permettant de voir les offres validées application étudiant
CREATE OR REPLACE FUNCTION ecole.voir_offres_validees(semestre_etudiant CHAR(2))
RETURNS TABLE (
    code_offre VARCHAR(5),
    nom_entreprise VARCHAR(20),
    adresse_entreprise VARCHAR(50),
    description_offre VARCHAR(100),
    mots_cles TEXT
) AS $$
BEGIN
    RETURN QUERY
    SELECT
        os.code AS code_offre,
        e.nom AS nom_entreprise,
        e.adresse AS adresse_entreprise,
        os.description AS description_offre,
        CONCAT_WS(', ', mc1.mot, mc2.mot, mc3.mot) AS mots_cles
    FROM
        ecole.offres_stages os
    JOIN ecole.entreprises e ON os.entreprise = e.id_entreprise
    LEFT JOIN ecole.mots_cles mc1 ON os.mot_cle_1 = mc1.id_mot
    LEFT JOIN ecole.mots_cles mc2 ON os.mot_cle_2 = mc2.id_mot
    LEFT JOIN ecole.mots_cles mc3 ON os.mot_cle_3 = mc3.id_mot
    WHERE
        os.etat = 'validée'
        AND os.semestre = semestre_etudiant;
END;
$$ LANGUAGE plpgsql;

-- fonction recherche d'offres par mot clés application étudiant
CREATE OR REPLACE FUNCTION ecole.rechercher_offre_par_mot_cle(mot_cle VARCHAR(10), semestre_etudiant CHAR(2))
RETURNS TABLE (
    code_offre VARCHAR(5),
    nom_entreprise VARCHAR(20),
    adresse_entreprise VARCHAR(20),
    description_offre VARCHAR(100),
    mots_cles TEXT
) AS $$
BEGIN
    RETURN QUERY
    SELECT
        os.code AS code_offre,
        e.nom AS nom_entreprise,
        e.adresse AS adresse_entreprise,
        os.description AS description_offre,
        CONCAT_WS(', ', mc1.mot, mc2.mot, mc3.mot) AS mots_cles
    FROM
        ecole.offres_stages os
    LEFT JOIN
        ecole.entreprises e ON os.entreprise = e.id_entreprise
    LEFT JOIN
        ecole.mots_cles mc1 ON os.mot_cle_1 = mc1.id_mot
    LEFT JOIN
        ecole.mots_cles mc2 ON os.mot_cle_2 = mc2.id_mot
    LEFT JOIN
        ecole.mots_cles mc3 ON os.mot_cle_3 = mc3.id_mot
    WHERE
        os.etat = 'validée'
        AND os.semestre = semestre_etudiant
        AND (mc1.mot = mot_cle OR mc2.mot = mot_cle OR mc3.mot = mot_cle);
END;
$$ LANGUAGE plpgsql;

-- Fonction pour poser des candidatures application étudiant
CREATE OR REPLACE FUNCTION ecole.poser_candidatures(id_etudiant INTEGER, code_offre VARCHAR(5), motivation VARCHAR(100))
RETURNS VOID AS $$
DECLARE
    v_offre_stage_id INTEGER;
BEGIN
    -- Récupérer l'id de l'offre de stage à partir du code_offre
    SELECT id_offre INTO v_offre_stage_id
    FROM ecole.offres_stages os
    WHERE os.code = code_offre;

    -- Vérifier si l'offre de stage existe
    IF v_offre_stage_id IS NOT NULL THEN
        -- Insérer la candidature avec l'id de l'offre de stage
        INSERT INTO ecole.candidatures VALUES (DEFAULT, id_etudiant, v_offre_stage_id, motivation, DEFAULT);
    ELSE
        RAISE EXCEPTION 'L''offre de stage avec le code % n''existe pas.', code_offre;
    END IF;
END;
$$ LANGUAGE plpgsql;

-- Trigger pour table candidature application étudiant
CREATE OR REPLACE FUNCTION ecole.trigger_candidatures() RETURNS TRIGGER AS $$
DECLARE
    candidature_acceptee INT;
    candidature_pour_offre INT;
    offre_etat VARCHAR(11);
    offre_semestre CHAR(2);
    v_offre_stage INTEGER;
BEGIN
    v_offre_stage := NEW.offre_stage;
    -- Vérifier si l'étudiant a déjà une candidature acceptée
    SELECT COUNT(*)
    FROM ecole.candidatures
    WHERE etudiant = NEW.etudiant AND etat = 'acceptée'
    INTO candidature_acceptee;

    -- Vérifier si l'étudiant a déjà posé sa candidature pour cette offre
    SELECT COUNT(*)
    FROM ecole.candidatures
    WHERE offre_stage = v_offre_stage
    AND etudiant = NEW.etudiant
    AND id_candidature <> NEW.id_candidature
    INTO candidature_pour_offre;

    -- Vérifier l'état de l'offre et le semestre
    SELECT etat
    FROM ecole.offres_stages os
    WHERE os.id_offre = v_offre_stage
    INTO offre_etat;

    --Vérifier le semestre
    SELECT os.semestre
    FROM ecole.offres_stages os
    WHERE os.id_offre = v_offre_stage
    INTO offre_semestre;

    IF candidature_acceptee = 0
       AND candidature_pour_offre = 0
       AND offre_etat = 'validée'
       AND offre_semestre = (SELECT semestre FROM ecole.etudiants e WHERE e.id_etudiant = NEW.etudiant)
        THEN
            RAISE NOTICE 'Candidature acceptée.';
    ELSE IF candidature_pour_offre > 0
        THEN
            RAISE EXCEPTION 'Impossible de poser une candidature car déjà une candidature pour ce stage';
        ELSE IF offre_etat <> 'validée'
        THEN
            RAISE EXCEPTION 'Impossible de poser candidature car offre pas validée';
        ELSE IF offre_semestre <> (SELECT semestre FROM ecole.etudiants e WHERE e.id_etudiant = NEW.etudiant)
        THEN
            RAISE EXCEPTION 'Impossible de poser candidature car mauvais semestre';
        ELSE IF candidature_acceptee != 0
        THEN
            RAISE EXCEPTION 'Impossible car déjà une candidature acceptée';
        ELSE
        -- Supprimer la candidature si les conditions ne sont pas remplies
        DELETE FROM ecole.candidatures
        WHERE etudiant = NEW.etudiant AND offre_stage = v_offre_stage;

        RAISE NOTICE 'Impossible de poser une candidature.';
        END IF;
        END IF;
        END IF;
        END IF;
    END IF;
    RETURN NEW;
END$$
LANGUAGE plpgsql;

-- Trigger for candidatures table application étudiant
CREATE TRIGGER trigger_candidatures
AFTER INSERT ON ecole.candidatures
FOR EACH ROW
EXECUTE PROCEDURE ecole.trigger_candidatures();

-- fonction get offres étudiants par id_etudiant, application étudiant
CREATE OR REPLACE FUNCTION ecole.get_offres_etudiant(id_etudiant INTEGER)
RETURNS TABLE (
    code_offre VARCHAR(5),
    nom_entreprise VARCHAR(20),
    etat_candidature VARCHAR(11)
) AS $$
BEGIN
    RETURN QUERY
    SELECT
        os.code AS code_offre,
        e.nom AS nom_entreprise,
        c.etat AS etat_candidature
    FROM
        ecole.candidatures c,
        ecole.offres_stages os,
        ecole.entreprises e
    WHERE
        c.offre_stage = os.id_offre
        AND os.entreprise = e.id_entreprise
        AND c.etudiant = id_etudiant;
END;
$$ LANGUAGE plpgsql;

--Fonction annuler candidatures, application étudiant
CREATE OR REPLACE FUNCTION ecole.annuler_candidatures(offre_stage_code VARCHAR(5), etudiant_id INT)

RETURNS TABLE(annulation_echouee BOOLEAN) AS $$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM ecole.candidatures c
        JOIN ecole.offres_stages o ON c.offre_stage = o.id_offre
        WHERE o.code = offre_stage_code AND c.etudiant = etudiant_id AND c.etat = 'en attente'
    ) THEN
        UPDATE ecole.candidatures
        SET etat = 'annulée'
        WHERE offre_stage IN (SELECT os.id_offre FROM ecole.offres_stages os WHERE os.code = offre_stage_code)
            AND etudiant = etudiant_id
            AND etat = 'en attente';

        RAISE NOTICE 'Candidature annulée avec succès.';
        RETURN QUERY SELECT false AS annulation_echouee;
    ELSE
        RAISE NOTICE 'Impossible d''annuler la candidature. Elle n''existe pas ou n''est pas en attente.';
        RETURN QUERY SELECT true AS annulation_echouee;
    END IF;
END;
$$ LANGUAGE plpgsql;

-- Partie Lionel Janssens

--Fonction entreprise 1
--encoder offre de stage avec vérification que pas de stage attribué au semestre du nouveau stage encodé.
CREATE OR REPLACE FUNCTION ecole.encoder_offre(
    id_entreprise CHAR(3),
    description_offre VARCHAR(50),
    semestre_offre CHAR(2)
) RETURNS VOID AS $$
DECLARE
    new_code VARCHAR(10);
BEGIN
    -- Vérifier si l'entreprise à déjà une offre attribuée pour le semestre
    IF EXISTS (
        SELECT 1
        FROM ecole.offres_stages
        WHERE entreprise = id_entreprise AND semestre = semestre_offre AND etat = 'attribuée'
    ) THEN
        RAISE EXCEPTION 'L''entreprise a déjà une offre attribuée pour le semestre spécifié.';
    END IF;

    -- Générer le code pour la nouvelle offre
    SELECT COUNT(*) +1
    INTO new_code
    FROM ecole.offres_stages
    WHERE entreprise = id_entreprise;

    new_code := id_entreprise || new_code;

    -- Insert dans la table offres_stages
    INSERT INTO ecole.offres_stages (
        semestre,
        code,
        entreprise,
        description,
        etat
    ) VALUES (
        semestre_offre,
        new_code,
        id_entreprise,
        description_offre,
        'non validée'
    );
END;
$$ LANGUAGE 'plpgsql';

--test Fonction entreprise 1
--SELECT ecole.encoder_offre('VIN', 'nouveau stage test', 'Q2');


--Fonction entreprise 2
--voir les mots-clés disponibles
CREATE OR REPLACE FUNCTION ecole.liste_mots_cles()
RETURNS TABLE (
    id_mot_cle INTEGER,
    mot_cle VARCHAR(10)
) AS $$
BEGIN
    RETURN QUERY
    SELECT id_mot AS id_mot_cle, mot AS mot_cle
    FROM ecole.mots_cles;
END;
$$ LANGUAGE 'plpgsql';

--test fonction entreprise 2
--SELECT * FROM ecole.liste_mots_cles();


-- Fonction entreprise 3
-- Ajouter un mot-clé à une de ses offres de stage
CREATE OR REPLACE FUNCTION ecole.ajouter_mot_cle_offre(
    code_offre VARCHAR(5),
    mot_cle VARCHAR(10),
    id_entreprise_param CHAR(3)
) RETURNS VOID AS $$
DECLARE
    etat_offre VARCHAR(11);
    entreprise_offre CHAR(3);
    empty_column INTEGER;
    mot_cle_id INTEGER;
    mot_cle_existe INTEGER;
BEGIN
    -- Vérifier si l'offre existe
    SELECT etat, entreprise
    INTO etat_offre, entreprise_offre
    FROM ecole.offres_stages
    WHERE code = code_offre;

    -- Vérifier l'état de l'offre
    IF etat_offre IN ('attribuée', 'annulée') THEN
        RAISE EXCEPTION 'Impossible d''ajouter un mot-clé à une offre dans l''état "%"', etat_offre;
    END IF;

    -- Vérifier si l'offre fait partie de l'entreprise
    IF entreprise_offre <> id_entreprise_param THEN
        RAISE EXCEPTION 'L''offre de stage ne fait pas partie de votre entreprise.';
    END IF;

    -- Trouver l'id du nouveau mot_clé
    SELECT mc.id_mot
    FROM ecole.mots_cles mc
    WHERE mot = mot_cle
    INTO mot_cle_id;

    -- Vérifier si le mot-cle existe dans la table mots_cles
    IF mot_cle_id IS NULL THEN
        RAISE EXCEPTION 'Le mot-clé spécifié n''existe pas dans la table mots_cles.';
    END IF;

    -- Vérifier si le mot-clé existe déjà
    SELECT
    CASE
        WHEN mot_cle_1 = mot_cle_id THEN 0
        WHEN mot_cle_2 = mot_cle_id THEN 0
        WHEN mot_cle_3 = mot_cle_id THEN 0
        ELSE 1
    END
    INTO mot_cle_existe
    FROM ecole.offres_stages
    WHERE code = code_offre;

    IF mot_cle_existe = 0 THEN
        RAISE EXCEPTION 'L''offre contient déjà ce mot_clé.';
    end if;

    -- Trouver la première colonne vide pour le mot-cle
    SELECT
        CASE
            WHEN mot_cle_1 IS NULL THEN 1
            WHEN mot_cle_2 IS NULL THEN 2
            WHEN mot_cle_3 IS NULL THEN 3
            ELSE 0
        END
    INTO empty_column
    FROM ecole.offres_stages
    WHERE code = code_offre;

    -- Vérifier si une colonne vide a été trouvée
    IF empty_column = 0 THEN
        RAISE EXCEPTION 'L''offre de stage a atteint le nombre maximal de mots-clés (3).';
    END IF;

    -- Ajouter le mot-clé à l'offre
    EXECUTE 'UPDATE ecole.offres_stages SET mot_cle_' || empty_column || ' = (SELECT id_mot FROM ecole.mots_cles WHERE mot = $1) WHERE code = $2'
    USING mot_cle, code_offre;

END;
$$ LANGUAGE 'plpgsql';

--test fonction entreprise 3
--SELECT ecole.ajouter_mot_cle_offre('VIN2', 'Java', 'VIN');


--Fonction entreprise 4
--voir ses offres de stages avec etudiant si offre attribuée.
CREATE OR REPLACE FUNCTION ecole.voir_offres(entreprise_stage CHAR(3))
    RETURNS TABLE(
        code_offre VARCHAR(5),
        description_offre VARCHAR(50),
        semestre_offre CHAR(2),
        etat_offre VARCHAR(11),
        candidatures_en_attente INTEGER,
        nom_etudiant VARCHAR(20)
    ) AS $$
BEGIN
    RETURN QUERY
SELECT
    os.code::VARCHAR(5),
    os.description::VARCHAR(50),
    os.semestre::CHAR(2),
    os.etat::VARCHAR(11),
    COUNT(c.id_candidature)::INTEGER AS candidatures_en_attente,
    COALESCE(MAX(CASE WHEN c.etat = 'acceptée' THEN e.nom END)::VARCHAR(20), 'Pas attribuée'::VARCHAR(20)) AS nom_etudiant

    FROM
        ecole.offres_stages os
    LEFT JOIN ecole.candidatures c ON os.id_offre = c.offre_stage
    LEFT JOIN ecole.etudiants e ON c.etudiant = e.id_etudiant
    WHERE
        os.entreprise = entreprise_stage
    GROUP BY
        os.code, os.description, os.semestre, os.etat;

END;
$$ LANGUAGE 'plpgsql';

--test fonction 4
--SELECT ecole.voir_offres('VIN');
--problème pour si l'offre de stage est attribuée


--fonction entreprise 5
--voir candidatures pour une de ses offres de stage
CREATE OR REPLACE FUNCTION ecole.voir_candidatures_offre(
    code_offre VARCHAR(5)
) RETURNS TABLE(
    etat_candidature VARCHAR(11),
    nom_etudiant VARCHAR(20),
    prenom_etudiant VARCHAR(20),
    adresse_mail_etudiant VARCHAR(30),
    motivation_etudiant VARCHAR(100)
) AS $$
BEGIN
    RETURN QUERY
    SELECT
        c.etat,
        e.nom,
        e.prenom,
        e.adresse_mail,
        c.motivation
    FROM
        ecole.candidatures c
    JOIN ecole.etudiants e ON c.etudiant = e.id_etudiant
    JOIN ecole.offres_stages os ON c.offre_stage = os.id_offre
    WHERE
        os.code = code_offre;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Il n''y a pas de candidatures pour cette offre ou vous n''avez pas d''offre ayant ce code.';
    END IF;

END;
$$ LANGUAGE 'plpgsql';

--test fonction entreprise 5
--SELECT * FROM ecole.voir_candidatures_offre('VIN1');


--fonction entreprise 6
--selectionner etudiant pour une offre de stage
CREATE OR REPLACE FUNCTION ecole.selectionner_etudiant(
    code_offre VARCHAR(5),
    adresse_mail_etudiant VARCHAR(30),
    id_entreprise_param CHAR(3)
) RETURNS VOID AS $$
DECLARE
    etat_offre VARCHAR(11);
    entreprise_offre CHAR(3);
BEGIN
    -- Vérifier si l'offre existe
    SELECT etat, entreprise
    INTO etat_offre, entreprise_offre
    FROM ecole.offres_stages
    WHERE code = code_offre;

    -- vérifier si l'offre n'est pas déjà validée
    IF etat_offre <> 'validée' THEN
        RAISE EXCEPTION 'Impossible de sélectionner un étudiant pour une offre dans l''état "%"', etat_offre;
    END IF;

    -- vérifier si l'offre fait partie de l'entreprise
    IF entreprise_offre <> id_entreprise_param THEN
        RAISE EXCEPTION 'L''offre de stage ne fait pas partie de votre entreprise.';
    END IF;

    -- Vérifier si l'étudiant n'a pas annulé sa candidature
    IF (SELECT etat FROM ecole.candidatures
        WHERE offre_stage = (SELECT id_offre FROM ecole.offres_stages WHERE code = code_offre)
        AND etudiant = (SELECT id_etudiant FROM ecole.etudiants WHERE adresse_mail = adresse_mail_etudiant)) <> 'annulée' THEN

        -- Update de l'offre à attribuée
        UPDATE ecole.offres_stages
        SET etat = 'attribuée'
        WHERE code = code_offre;

        -- Update de la candidature à acceptée
        UPDATE ecole.candidatures
        SET etat = 'acceptée'
        WHERE offre_stage = (SELECT id_offre FROM ecole.offres_stages WHERE code = code_offre)
        AND etudiant = (SELECT id_etudiant FROM ecole.etudiants WHERE adresse_mail = adresse_mail_etudiant);

        -- Update des candidatures pour cette offre à annulée
        UPDATE ecole.candidatures
        SET etat = 'annulée'
        WHERE offre_stage = (SELECT id_offre FROM ecole.offres_stages WHERE code = code_offre)
        AND etudiant <> (SELECT id_etudiant FROM ecole.etudiants WHERE adresse_mail = adresse_mail_etudiant)
        AND etat = 'en attente';

    ELSE
        RAISE EXCEPTION 'L''étudiant a annulé sa candidature.';
    END IF;

END;
$$ LANGUAGE 'plpgsql';

--test fonction entreprise 6
--SELECT ecole.selectionner_etudiant('VIN1', 'j.d@vinci.be','VIN');


--fonction entreprise 7
--annuler une offre de stage
CREATE OR REPLACE FUNCTION ecole.annuler_offre(
    code_offre VARCHAR(5),
    id_entreprise_param CHAR(3)
) RETURNS VOID AS $$
DECLARE
    etat_offre VARCHAR(11);
    entreprise_offre CHAR(3);
BEGIN
    -- Vérifier si l'offre existe
    SELECT etat, entreprise
    INTO etat_offre, entreprise_offre
    FROM ecole.offres_stages
    WHERE code = code_offre;

    -- Vérifier si l'offre appartient à l'entreprise
    IF entreprise_offre <> id_entreprise_param THEN
        RAISE EXCEPTION 'L''offre de stage ne fait pas partie de votre entreprise.';
    END IF;

    -- Vérifier l'état de l'offre
    IF etat_offre IN ('attribuée', 'annulée') THEN
        RAISE EXCEPTION 'Impossible d''annuler une offre dans l''état "%"', etat_offre;
    END IF;

    -- Update offre à "annullée"
    UPDATE ecole.offres_stages
    SET etat = 'annulée'
    WHERE code = code_offre;

    -- Update toutes les candidatures pour l'offre à "refusée"
    UPDATE ecole.candidatures
    SET etat = 'refusée'
    WHERE offre_stage = (SELECT id_offre FROM ecole.offres_stages WHERE code = code_offre)::INTEGER AND etat = 'en attente';

END;
$$ LANGUAGE 'plpgsql';

--test fontion entreprise 7
--SELECT ecole.annuler_offre('VIN2','VIN');