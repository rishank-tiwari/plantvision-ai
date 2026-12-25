BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "community_post" (
    "id" bigserial PRIMARY KEY,
    "authUserId" uuid NOT NULL,
    "authorName" text NOT NULL DEFAULT 'Plant Enthusiast'::text,
    "sourcePlantId" bigint,
    "sourceScanId" bigint,
    "imageStorageId" text NOT NULL DEFAULT 'public'::text,
    "imagePath" text NOT NULL,
    "title" text NOT NULL,
    "caption" text NOT NULL,
    "speciesName" text NOT NULL,
    "healthScore" bigint,
    "healthStatus" text NOT NULL DEFAULT 'unknown'::text,
    "tags" text,
    "likeCount" bigint NOT NULL DEFAULT 0,
    "commentCount" bigint NOT NULL DEFAULT 0,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE INDEX "community_post_created_idx" ON "community_post" USING btree ("createdAt");
CREATE INDEX "community_post_species_idx" ON "community_post" USING btree ("speciesName");
CREATE INDEX "community_post_auth_user_idx" ON "community_post" USING btree ("authUserId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "plant" (
    "id" bigserial PRIMARY KEY,
    "authUserId" uuid NOT NULL,
    "nickname" text NOT NULL,
    "commonName" text NOT NULL,
    "scientificName" text,
    "location" text,
    "coverImageStorageId" text NOT NULL DEFAULT 'private'::text,
    "coverImagePath" text,
    "latestHealthScore" bigint,
    "latestHealthStatus" text NOT NULL DEFAULT 'unknown'::text,
    "wateringIntervalDays" bigint NOT NULL DEFAULT 7,
    "lastWateredAt" timestamp without time zone,
    "nextWaterDueAt" timestamp without time zone,
    "notes" text,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE INDEX "plant_auth_user_updated_idx" ON "plant" USING btree ("authUserId", "updatedAt");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "plant_scan" (
    "id" bigserial PRIMARY KEY,
    "authUserId" uuid NOT NULL,
    "plantId" bigint,
    "imageStorageId" text NOT NULL DEFAULT 'private'::text,
    "imagePath" text NOT NULL,
    "mlStatus" text NOT NULL DEFAULT 'unavailable'::text,
    "mlModelName" text,
    "mlModelVersion" text,
    "mlTopLabel" text,
    "mlConfidence" double precision,
    "mlTopPredictionsJson" text,
    "aiStatus" text NOT NULL DEFAULT 'unavailable'::text,
    "aiModelName" text,
    "commonName" text,
    "scientificName" text,
    "family" text,
    "isPlantDetected" boolean NOT NULL DEFAULT true,
    "healthScore" bigint,
    "healthStatus" text NOT NULL DEFAULT 'unknown'::text,
    "aiSummary" text,
    "detectedIssuesJson" text,
    "preventionTips" text,
    "careWatering" text,
    "careLight" text,
    "careSoil" text,
    "careHumidity" text,
    "careToxicity" text,
    "imageQualityNotes" text,
    "status" text NOT NULL DEFAULT 'pendingUpload'::text,
    "createdAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" timestamp without time zone NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- Indexes
CREATE INDEX "plant_scan_auth_user_created_idx" ON "plant_scan" USING btree ("authUserId", "createdAt");
CREATE INDEX "plant_scan_plant_created_idx" ON "plant_scan" USING btree ("plantId", "createdAt");

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "community_post"
    ADD CONSTRAINT "community_post_fk_0"
    FOREIGN KEY("authUserId")
    REFERENCES "serverpod_auth_core_user"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "community_post"
    ADD CONSTRAINT "community_post_fk_1"
    FOREIGN KEY("sourcePlantId")
    REFERENCES "plant"("id")
    ON DELETE SET NULL
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "community_post"
    ADD CONSTRAINT "community_post_fk_2"
    FOREIGN KEY("sourceScanId")
    REFERENCES "plant_scan"("id")
    ON DELETE SET NULL
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "plant"
    ADD CONSTRAINT "plant_fk_0"
    FOREIGN KEY("authUserId")
    REFERENCES "serverpod_auth_core_user"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "plant_scan"
    ADD CONSTRAINT "plant_scan_fk_0"
    FOREIGN KEY("authUserId")
    REFERENCES "serverpod_auth_core_user"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "plant_scan"
    ADD CONSTRAINT "plant_scan_fk_1"
    FOREIGN KEY("plantId")
    REFERENCES "plant"("id")
    ON DELETE SET NULL
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR plantvision_ai
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('plantvision_ai', '20261222172608444-plantvision-initial-models', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261222172608444-plantvision-initial-models', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_idp
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_idp', '20261125164232178', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261125164232178', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_core
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_core', '20261016112140362', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112140362', "timestamp" = now();


COMMIT;
