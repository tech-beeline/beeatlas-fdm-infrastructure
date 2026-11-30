
DO $$
DECLARE
    v_checksum integer := -928066708;
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM information_schema.tables
        WHERE table_schema = 'techradar'
          AND table_name = 'flyway_schema_history'
    ) THEN
        RAISE NOTICE 'techradar-fix-v4: первый подъём (нет flyway_schema_history) — пропуск';
        RETURN;
    END IF;

    IF NOT EXISTS (
        SELECT 1
        FROM techradar.flyway_schema_history
        WHERE version = '4'
    ) THEN
        RAISE NOTICE 'techradar-fix-v4: нет записи V4 в history — пропуск';
        RETURN;
    END IF;

    IF v_checksum = 0 THEN
        RAISE EXCEPTION 'techradar-fix-v4: подставь checksum актуального V4 в v_checksum';
    END IF;

    UPDATE techradar.flyway_schema_history
    SET checksum = v_checksum
    WHERE version = '4'
      AND checksum IS DISTINCT FROM v_checksum;

    IF EXISTS (
        SELECT 1
        FROM information_schema.tables
        WHERE table_schema = 'techradar'
          AND table_name = 'tech'
    ) THEN
        UPDATE techradar.tech
        SET link = NULL
        WHERE link IN (
            'https://bwiki.beeline.ru/x/N-VsFg',
            'https://bwiki.beeline.ru/x/M-VsFg',
            'https://bwiki.beeline.ru/x/EPVsFg',
            'https://bwiki.beeline.ru/x/DvVsFg',
            'https://bwiki.beeline.ru/x/FPVsFg',
            'https://bwiki.beeline.ru/x/CtOmFg',
            'https://bwiki.beeline.ru/x/WvVsFg',
            'https://bwiki.beeline.ru/x/PdOmFg'
        );
    END IF;

    RAISE NOTICE 'techradar-fix-v4: checksum V4 обновлён, внутренние link очищены';
END $$;
