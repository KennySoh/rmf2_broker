create database "rmf_config";

\c rmf_config;
 
CREATE SCHEMA "SYSTEM";

--  SYSTEM      ----     DatabaseConnection
CREATE TABLE "SYSTEM"."DatabaseConnection"(
    "id" character varying(260) NOT NULL,
    "active" integer ,
    "config" jsonb not null ,
    "CreatedBy" character varying(260) ,
    "CreationTime" timestamp with time zone ,
    "description" text ,
    "type" character varying(260) ,
    "UpdatedBy" character varying(260) ,
    "UpdateTime" timestamp with time zone
);
ALTER TABLE ONLY "SYSTEM"."DatabaseConnection" ADD CONSTRAINT "SYSTEM_DatabaseConnection_KEY" PRIMARY KEY (
 "id"
);


--  SYSTEM      ----     data_saved_query
CREATE TABLE "SYSTEM"."data_saved_query"(
    "id" character varying(260) NOT NULL,
    "CreatedBy" character varying(260) ,
    "CreationTime" timestamp with time zone ,
    "desc" text ,
    "query" jsonb not null ,
    "UpdatedBy" character varying(260) ,
    "UpdateTime" timestamp with time zone
);
ALTER TABLE ONLY "SYSTEM"."data_saved_query" ADD CONSTRAINT "SYSTEM_data_saved_query_KEY" PRIMARY KEY (
 "id"
);


--  SYSTEM      ----     ProxyRequest
CREATE TABLE "SYSTEM"."ProxyRequest"(
    "id" character varying(260) NOT NULL,
    "context" text[] ,
    "CreatedBy" character varying(260) ,
    "CreationTime" timestamp with time zone ,
    "interval" integer ,
    "pipeline" character varying(260) ,
    "query" character varying(260) ,
    "servicePath" character varying(260) ,
    "UpdatedBy" character varying(260) ,
    "UpdateTime" timestamp with time zone
);
ALTER TABLE ONLY "SYSTEM"."ProxyRequest" ADD CONSTRAINT "SYSTEM_ProxyRequest_KEY" PRIMARY KEY (
 "id"
);


--  SYSTEM      ----     EventDataModel
CREATE TABLE "SYSTEM"."EventDataModel"(
    "id" character varying(260) NOT NULL,
    "CreatedBy" character varying(260) ,
    "CreationTime" timestamp with time zone ,
    "data" jsonb not null ,
    "description" text ,
    "UpdatedBy" character varying(260) ,
    "UpdateTime" timestamp with time zone
);
ALTER TABLE ONLY "SYSTEM"."EventDataModel" ADD CONSTRAINT "SYSTEM_EventDataModel_KEY" PRIMARY KEY (
 "id"
);


--  SYSTEM      ----     OrionYamlModel
CREATE TABLE "SYSTEM"."OrionYamlModel"(
    "id" character varying(260) NOT NULL,
    "CreatedBy" character varying(260) ,
    "CreationTime" timestamp with time zone ,
    "description" text ,
    "fileData" text ,
    "filename" character varying(260) ,
    "UpdatedBy" character varying(260) ,
    "UpdateTime" timestamp with time zone
);
ALTER TABLE ONLY "SYSTEM"."OrionYamlModel" ADD CONSTRAINT "SYSTEM_OrionYamlModel_KEY" PRIMARY KEY (
 "id"
);


--  SYSTEM      ----     OrionDataModel
CREATE TABLE "SYSTEM"."OrionDataModel"(
    "id" character varying(260) NOT NULL,
    "context" text[] ,
    "CreatedBy" character varying(260) ,
    "CreationTime" timestamp with time zone ,
    "data" jsonb not null ,
    "description" text ,
    "modelName" character varying(260) ,
    "UpdatedBy" character varying(260) ,
    "UpdateTime" timestamp with time zone
);
ALTER TABLE ONLY "SYSTEM"."OrionDataModel" ADD CONSTRAINT "SYSTEM_OrionDataModel_KEY" PRIMARY KEY (
 "id"
);


--  SYSTEM      ----     DataTypePipeline
CREATE TABLE "SYSTEM"."DataTypePipeline"(
    "id" character varying(260) NOT NULL,
    "context" text[] ,
    "CreatedBy" character varying(260) ,
    "CreationTime" timestamp with time zone ,
    "sink" text[] ,
    "UpdatedBy" character varying(260) ,
    "UpdateTime" timestamp with time zone
);
ALTER TABLE ONLY "SYSTEM"."DataTypePipeline" ADD CONSTRAINT "SYSTEM_DataTypePipeline_KEY" PRIMARY KEY (
 "id"
);
