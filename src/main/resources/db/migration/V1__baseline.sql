-- The schema as Hibernate built it before Flyway. Databases from that time are taken over as version 1 without running this.

CREATE TABLE public.admins (
    id uuid NOT NULL
);

CREATE TABLE public.doctors (
    grade character varying(255) NOT NULL,
    license_number character varying(255) NOT NULL,
    specialization character varying(255) NOT NULL,
    id uuid NOT NULL,
    CONSTRAINT doctors_grade_check CHECK (grade IN ('HOUSE_OFFICER', 'MEDICAL_OFFICER', 'JUNIOR_RESIDENT', 'SENIOR_RESIDENT', 'CHIEF_RESIDENT', 'FELLOW', 'CONSULTANT', 'CHIEF_MEDICAL_DIRECTOR'))
);

CREATE TABLE public.nurses (
    grade character varying(255) NOT NULL,
    license_number character varying(255) NOT NULL,
    specialization character varying(255),
    id uuid NOT NULL,
    CONSTRAINT nurses_grade_check CHECK (grade IN ('STUDENT_NURSE', 'STAFF_NURSE', 'NURSING_OFFICER', 'SENIOR_NURSING_OFFICER', 'NURSE_PRACTITIONER', 'ASSISTANT_CHIEF_NURSING_OFFICER', 'CHIEF_NURSING_OFFICER', 'DIRECTOR_OF_NURSING'))
);

CREATE TABLE public.users (
    id uuid NOT NULL,
    first_name character varying(255) NOT NULL,
    last_name character varying(255) NOT NULL,
    photo_url character varying(255),
    public_id uuid NOT NULL
);

ALTER TABLE ONLY public.admins
    ADD CONSTRAINT admins_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.doctors
    ADD CONSTRAINT doctors_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.nurses
    ADD CONSTRAINT nurses_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.doctors
    ADD CONSTRAINT uk1xu5x0jae737xae254t4rgcd1 UNIQUE (license_number);

ALTER TABLE ONLY public.nurses
    ADD CONSTRAINT ukpj999ouhhwnwc50bc97u9mrea UNIQUE (license_number);

ALTER TABLE ONLY public.users
    ADD CONSTRAINT uks24bux761rbgowsl7a4b386ba UNIQUE (public_id);

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);

ALTER TABLE ONLY public.admins
    ADD CONSTRAINT fkanhsicqm3lc8ya77tr7r0je18 FOREIGN KEY (id) REFERENCES public.users(id);

ALTER TABLE ONLY public.nurses
    ADD CONSTRAINT fkdsibo75qi1twd2lpr1cogs773 FOREIGN KEY (id) REFERENCES public.users(id);

ALTER TABLE ONLY public.doctors
    ADD CONSTRAINT fkgisys6qm9qflq8w4npdhxafne FOREIGN KEY (id) REFERENCES public.users(id);

