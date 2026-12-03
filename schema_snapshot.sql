--
-- PostgreSQL database dump
--

\restrict I2ll64guCm7T6KYrwMGOq0sngJkf0GDXrH37OmhNtwJLvh8IuKRgnbIzIBcwyEJ

-- Dumped from database version 16.14
-- Dumped by pg_dump version 16.14

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Name: public; Type: SCHEMA; Schema: -; Owner: postgres
--

-- *not* creating schema, since initdb creates it


ALTER SCHEMA public OWNER TO postgres;

--
-- Name: SCHEMA public; Type: COMMENT; Schema: -; Owner: postgres
--

COMMENT ON SCHEMA public IS '';


--
-- Name: AppointmentStatus; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public."AppointmentStatus" AS ENUM (
    'PENDING',
    'AWAITING_PAYMENT',
    'CONFIRMED',
    'PAID',
    'COMPLETED',
    'CANCELLED',
    'EXPIRED',
    'NO_SHOW',
    'FAILED',
    'REFUNDED'
);


ALTER TYPE public."AppointmentStatus" OWNER TO postgres;

--
-- Name: BookingType; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public."BookingType" AS ENUM (
    'ALL',
    'HOSPITAL',
    'ON_DEMAND',
    'ONLINE'
);


ALTER TYPE public."BookingType" OWNER TO postgres;

--
-- Name: ConsentStatus; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public."ConsentStatus" AS ENUM (
    'PENDING',
    'GRANTED',
    'REVOKED',
    'EXPIRED'
);


ALTER TYPE public."ConsentStatus" OWNER TO postgres;

--
-- Name: ConsultationAttachmentStatus; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public."ConsultationAttachmentStatus" AS ENUM (
    'PENDING',
    'READY',
    'FAILED',
    'DELETED'
);


ALTER TYPE public."ConsultationAttachmentStatus" OWNER TO postgres;

--
-- Name: ConsultationChannel; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public."ConsultationChannel" AS ENUM (
    'CHAT',
    'VIDEO'
);


ALTER TYPE public."ConsultationChannel" OWNER TO postgres;

--
-- Name: ConsultationMessageType; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public."ConsultationMessageType" AS ENUM (
    'TEXT',
    'IMAGE',
    'DOCUMENT',
    'SYSTEM'
);


ALTER TYPE public."ConsultationMessageType" OWNER TO postgres;

--
-- Name: ConsultationRequestMode; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public."ConsultationRequestMode" AS ENUM (
    'SCHEDULED',
    'ON_DEMAND'
);


ALTER TYPE public."ConsultationRequestMode" OWNER TO postgres;

--
-- Name: ConsultationSenderType; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public."ConsultationSenderType" AS ENUM (
    'PATIENT',
    'DOCTOR',
    'SYSTEM'
);


ALTER TYPE public."ConsultationSenderType" OWNER TO postgres;

--
-- Name: ConsultationStatus; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public."ConsultationStatus" AS ENUM (
    'SCHEDULED',
    'WAITING',
    'ACCEPTED',
    'ACTIVE',
    'COMPLETED',
    'CANCELLED',
    'EXPIRED'
);


ALTER TYPE public."ConsultationStatus" OWNER TO postgres;

--
-- Name: DataSource; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public."DataSource" AS ENUM (
    'MANUAL',
    'EXCEL',
    'API'
);


ALTER TYPE public."DataSource" OWNER TO postgres;

--
-- Name: EncounterStatus; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public."EncounterStatus" AS ENUM (
    'IN_PROGRESS',
    'COMPLETED',
    'PUBLISHED',
    'CANCELLED'
);


ALTER TYPE public."EncounterStatus" OWNER TO postgres;

--
-- Name: Gender; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public."Gender" AS ENUM (
    'MALE',
    'FEMALE',
    'OTHER'
);


ALTER TYPE public."Gender" OWNER TO postgres;

--
-- Name: HospitalType; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public."HospitalType" AS ENUM (
    'PUBLIC',
    'PRIVATE',
    'INTERNATIONAL'
);


ALTER TYPE public."HospitalType" OWNER TO postgres;

--
-- Name: MatchingStatus; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public."MatchingStatus" AS ENUM (
    'MATCHED',
    'PENDING',
    'UNMATCHED'
);


ALTER TYPE public."MatchingStatus" OWNER TO postgres;

--
-- Name: NotificationType; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public."NotificationType" AS ENUM (
    'BOOKING_CONFIRMED',
    'PAYMENT_SUCCESS',
    'REMINDER',
    'CANCELLED',
    'RESCHEDULED',
    'EXPIRED',
    'CONSULTATION_MESSAGE',
    'CONSULTATION_STATUS',
    'SYSTEM'
);


ALTER TYPE public."NotificationType" OWNER TO postgres;

--
-- Name: ObservationCategory; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public."ObservationCategory" AS ENUM (
    'VITAL_SIGNS',
    'LAB_RESULT',
    'IMAGING'
);


ALTER TYPE public."ObservationCategory" OWNER TO postgres;

--
-- Name: PartnerRequestStatus; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public."PartnerRequestStatus" AS ENUM (
    'PENDING',
    'CONTACTED',
    'APPROVED',
    'REJECTED'
);


ALTER TYPE public."PartnerRequestStatus" OWNER TO postgres;

--
-- Name: PartnerType; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public."PartnerType" AS ENUM (
    'HOSPITAL',
    'DOCTOR'
);


ALTER TYPE public."PartnerType" OWNER TO postgres;

--
-- Name: PartnershipStatus; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public."PartnershipStatus" AS ENUM (
    'ACTIVE',
    'PAUSED',
    'TERMINATED'
);


ALTER TYPE public."PartnershipStatus" OWNER TO postgres;

--
-- Name: PaymentMethod; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public."PaymentMethod" AS ENUM (
    'VNPAY',
    'CASH',
    'BANKING',
    'MOMO',
    'VIETQR',
    'CARD'
);


ALTER TYPE public."PaymentMethod" OWNER TO postgres;

--
-- Name: PaymentStatus; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public."PaymentStatus" AS ENUM (
    'PENDING',
    'PROCESSING',
    'PAID',
    'FAILED',
    'REFUNDED',
    'EXPIRED'
);


ALTER TYPE public."PaymentStatus" OWNER TO postgres;

--
-- Name: ReportReason; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public."ReportReason" AS ENUM (
    'INAPPROPRIATE_LANGUAGE',
    'FALSE_INFORMATION',
    'SPAM_ADVERTISEMENT',
    'PRIVACY_VIOLATION',
    'OTHER'
);


ALTER TYPE public."ReportReason" OWNER TO postgres;

--
-- Name: ReviewStatus; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public."ReviewStatus" AS ENUM (
    'PENDING',
    'APPROVED',
    'REJECTED',
    'HIDDEN'
);


ALTER TYPE public."ReviewStatus" OWNER TO postgres;

--
-- Name: ReviewTargetType; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public."ReviewTargetType" AS ENUM (
    'DOCTOR',
    'HOSPITAL'
);


ALTER TYPE public."ReviewTargetType" OWNER TO postgres;

--
-- Name: Role; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public."Role" AS ENUM (
    'PATIENT',
    'DOCTOR',
    'ADMIN',
    'HOSPITAL_ADMIN'
);


ALTER TYPE public."Role" OWNER TO postgres;

--
-- Name: ScheduleExceptionType; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public."ScheduleExceptionType" AS ENUM (
    'DAY_OFF',
    'BLOCK_TIME'
);


ALTER TYPE public."ScheduleExceptionType" OWNER TO postgres;

--
-- Name: ScheduleSource; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public."ScheduleSource" AS ENUM (
    'INTERNAL',
    'HIS_API'
);


ALTER TYPE public."ScheduleSource" OWNER TO postgres;

--
-- Name: SlotStatus; Type: TYPE; Schema: public; Owner: postgres
--

CREATE TYPE public."SlotStatus" AS ENUM (
    'AVAILABLE',
    'FULL',
    'BLOCKED',
    'CONFLICTED',
    'CANCELLED'
);


ALTER TYPE public."SlotStatus" OWNER TO postgres;

SET default_tablespace = '';

SET default_table_access_method = heap;

--
-- Name: after_hours_specialty_configs; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.after_hours_specialty_configs (
    id text NOT NULL,
    "hospitalId" text NOT NULL,
    "specialtyId" text NOT NULL,
    "isActive" boolean DEFAULT true NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


ALTER TABLE public.after_hours_specialty_configs OWNER TO postgres;

--
-- Name: appointment_contact_logs; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.appointment_contact_logs (
    id text NOT NULL,
    "appointmentId" text NOT NULL,
    "staffId" text,
    "staffName" text,
    channel text DEFAULT 'PHONE'::text NOT NULL,
    outcome text DEFAULT 'NO_ANSWER'::text NOT NULL,
    note text,
    "contactedAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public.appointment_contact_logs OWNER TO postgres;

--
-- Name: appointment_slot_bookings; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.appointment_slot_bookings (
    id text NOT NULL,
    "appointmentId" text NOT NULL,
    "slotId" text NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public.appointment_slot_bookings OWNER TO postgres;

--
-- Name: appointment_slots; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.appointment_slots (
    id text NOT NULL,
    "doctorWorkplaceId" text NOT NULL,
    date date,
    "startTime" timestamp(3) without time zone NOT NULL,
    "endTime" timestamp(3) without time zone NOT NULL,
    capacity integer DEFAULT 1 NOT NULL,
    "bookedCount" integer DEFAULT 0 NOT NULL,
    "isAvailable" boolean DEFAULT true NOT NULL,
    "isActive" boolean DEFAULT true NOT NULL,
    status public."SlotStatus" DEFAULT 'AVAILABLE'::public."SlotStatus" NOT NULL,
    version integer DEFAULT 0 NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


ALTER TABLE public.appointment_slots OWNER TO postgres;

--
-- Name: appointment_status_histories; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.appointment_status_histories (
    id text NOT NULL,
    "appointmentId" text NOT NULL,
    status public."AppointmentStatus" NOT NULL,
    note text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public.appointment_status_histories OWNER TO postgres;

--
-- Name: appointments; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.appointments (
    "clinicRoomId" text,
    "serviceBookingMode" text,
    id text NOT NULL,
    "bookingCode" text NOT NULL,
    "patientProfileId" text NOT NULL,
    "slotId" text NOT NULL,
    "medicalServiceId" text,
    "userId" text NOT NULL,
    status public."AppointmentStatus" DEFAULT 'PENDING'::public."AppointmentStatus" NOT NULL,
    reason text,
    symptoms text,
    "totalPrice" numeric(65,30) DEFAULT 0 NOT NULL,
    "consultationFee" numeric(65,30) DEFAULT 0 NOT NULL,
    "serviceFee" numeric(65,30) DEFAULT 0 NOT NULL,
    "idempotencyKey" text,
    "expiresAt" timestamp(3) without time zone,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL,
    "cancelledAt" timestamp(3) without time zone,
    "completedAt" timestamp(3) without time zone,
    "reminderSentAt" timestamp(3) without time zone,
    "reminderCount" integer DEFAULT 0 NOT NULL,
    "checkInAt" timestamp(3) without time zone,
    "noShowAt" timestamp(3) without time zone
);


ALTER TABLE public.appointments OWNER TO postgres;

--
-- Name: audit_logs; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.audit_logs (
    id text NOT NULL,
    "userId" text NOT NULL,
    action text NOT NULL,
    success boolean DEFAULT true NOT NULL,
    description text,
    "entityType" text NOT NULL,
    "entityId" text,
    "oldValue" jsonb,
    "newValue" jsonb,
    "ipAddress" text,
    "userAgent" text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public.audit_logs OWNER TO postgres;

--
-- Name: clinic_room_sessions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.clinic_room_sessions (
    id text NOT NULL,
    "roomId" text NOT NULL,
    "medicalServiceId" text NOT NULL,
    "slotId" text NOT NULL,
    mode text NOT NULL
);


ALTER TABLE public.clinic_room_sessions OWNER TO postgres;

--
-- Name: clinic_rooms; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.clinic_rooms (
    id text NOT NULL,
    "hospitalId" text NOT NULL,
    "specialtyId" text NOT NULL,
    code text NOT NULL,
    name text NOT NULL,
    "isActive" boolean DEFAULT true NOT NULL
);


ALTER TABLE public.clinic_rooms OWNER TO postgres;

--
-- Name: consultation_attachments; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.consultation_attachments (
    id text NOT NULL,
    "consultationId" text NOT NULL,
    "messageId" text,
    "uploadedByUserId" text NOT NULL,
    status public."ConsultationAttachmentStatus" DEFAULT 'PENDING'::public."ConsultationAttachmentStatus" NOT NULL,
    type public."ConsultationMessageType" NOT NULL,
    "fileName" text NOT NULL,
    "mimeType" text NOT NULL,
    "sizeBytes" integer NOT NULL,
    "storageKey" text NOT NULL,
    "thumbnailKey" text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


ALTER TABLE public.consultation_attachments OWNER TO postgres;

--
-- Name: consultation_messages; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.consultation_messages (
    id text NOT NULL,
    "consultationId" text NOT NULL,
    "senderUserId" text NOT NULL,
    "senderType" public."ConsultationSenderType" NOT NULL,
    "messageType" public."ConsultationMessageType" DEFAULT 'TEXT'::public."ConsultationMessageType" NOT NULL,
    "clientMessageId" text NOT NULL,
    text text,
    "sentAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "deliveredAt" timestamp(3) without time zone,
    "readAt" timestamp(3) without time zone,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


ALTER TABLE public.consultation_messages OWNER TO postgres;

--
-- Name: consultation_sessions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.consultation_sessions (
    id text NOT NULL,
    "patientProfileId" text NOT NULL,
    "doctorId" text NOT NULL,
    "doctorWorkplaceId" text NOT NULL,
    "specialtyId" text NOT NULL,
    "appointmentId" text,
    "createdByUserId" text NOT NULL,
    "idempotencyKey" text NOT NULL,
    "requestMode" public."ConsultationRequestMode" DEFAULT 'SCHEDULED'::public."ConsultationRequestMode" NOT NULL,
    channel public."ConsultationChannel" DEFAULT 'CHAT'::public."ConsultationChannel" NOT NULL,
    status public."ConsultationStatus" DEFAULT 'SCHEDULED'::public."ConsultationStatus" NOT NULL,
    topic text NOT NULL,
    description text NOT NULL,
    "scheduledStartAt" timestamp(3) without time zone,
    "scheduledEndAt" timestamp(3) without time zone,
    "chatOpenAt" timestamp(3) without time zone,
    "acceptedAt" timestamp(3) without time zone,
    "startedAt" timestamp(3) without time zone,
    "completedAt" timestamp(3) without time zone,
    "cancelledAt" timestamp(3) without time zone,
    "expiresAt" timestamp(3) without time zone,
    "followUpUntil" timestamp(3) without time zone,
    "videoEnabled" boolean DEFAULT false NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


ALTER TABLE public.consultation_sessions OWNER TO postgres;

--
-- Name: device_tokens; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.device_tokens (
    id text NOT NULL,
    "userId" text NOT NULL,
    "deviceToken" text NOT NULL,
    "deviceType" text NOT NULL,
    "isActive" boolean DEFAULT true NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


ALTER TABLE public.device_tokens OWNER TO postgres;

--
-- Name: diagnoses; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.diagnoses (
    id text NOT NULL,
    "encounterId" text NOT NULL,
    "icdCode" text NOT NULL,
    "diseaseName" text NOT NULL,
    "isPrimary" boolean DEFAULT true NOT NULL,
    "isComplication" boolean DEFAULT false NOT NULL,
    "diagnosisType" text,
    note text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


ALTER TABLE public.diagnoses OWNER TO postgres;

--
-- Name: doctor_schedule_services; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.doctor_schedule_services (
    id text NOT NULL,
    "scheduleId" text NOT NULL,
    "medicalServiceId" text NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public.doctor_schedule_services OWNER TO postgres;

--
-- Name: doctor_schedules; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.doctor_schedules (
    id text NOT NULL,
    "doctorWorkplaceId" text NOT NULL,
    "bookingType" public."BookingType" DEFAULT 'ALL'::public."BookingType" NOT NULL,
    "dayOfWeek" integer NOT NULL,
    "startTime" text NOT NULL,
    "endTime" text NOT NULL,
    "breakStart" text,
    "breakEnd" text,
    "slotDuration" integer,
    capacity integer DEFAULT 1 NOT NULL,
    "effectiveFrom" date DEFAULT CURRENT_TIMESTAMP,
    "effectiveTo" date,
    "isActive" boolean DEFAULT true NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


ALTER TABLE public.doctor_schedules OWNER TO postgres;

--
-- Name: doctor_workplaces; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.doctor_workplaces (
    id text NOT NULL,
    "doctorId" text NOT NULL,
    "hospitalId" text NOT NULL,
    "branchId" text,
    "specialtyId" text NOT NULL,
    "consultationFee" numeric(65,30) DEFAULT 0 NOT NULL,
    "position" text,
    "joinedAt" timestamp(3) without time zone,
    "isPrimary" boolean DEFAULT false NOT NULL,
    "isActive" boolean DEFAULT true NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


ALTER TABLE public.doctor_workplaces OWNER TO postgres;

--
-- Name: doctors; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.doctors (
    id text NOT NULL,
    "fullName" text NOT NULL,
    title text,
    "avatarUrl" text,
    qualification text NOT NULL,
    "yearsOfExperience" integer DEFAULT 0 NOT NULL,
    gender public."Gender",
    bio text,
    "externalId" text,
    source public."DataSource" DEFAULT 'MANUAL'::public."DataSource" NOT NULL,
    rating double precision DEFAULT 0 NOT NULL,
    "reviewCount" integer DEFAULT 0 NOT NULL,
    "consultationCount" integer DEFAULT 0 NOT NULL,
    "isActive" boolean DEFAULT true NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL,
    "deletedAt" timestamp(3) without time zone,
    "userId" text
);


ALTER TABLE public.doctors OWNER TO postgres;

--
-- Name: health_packages; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.health_packages (
    id text NOT NULL,
    "hospitalId" text NOT NULL,
    "specialtyId" text,
    name text NOT NULL,
    "thumbnailUrl" text,
    price numeric(65,30) DEFAULT 0 NOT NULL,
    "originalPrice" numeric(65,30),
    description text,
    duration integer DEFAULT 60 NOT NULL,
    services jsonb,
    "preparationNote" text,
    "estimatedResultTime" text,
    "isActive" boolean DEFAULT true NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


ALTER TABLE public.health_packages OWNER TO postgres;

--
-- Name: hospital_booking_configs; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.hospital_booking_configs (
    id text NOT NULL,
    "hospitalId" text NOT NULL,
    "bookingType" public."BookingType" DEFAULT 'ALL'::public."BookingType" NOT NULL,
    "maxAdvanceDays" integer DEFAULT 30 NOT NULL,
    "allowSaturday" boolean DEFAULT true NOT NULL,
    "allowSunday" boolean DEFAULT true NOT NULL,
    "minAdvanceMinutes" integer DEFAULT 60 NOT NULL,
    "defaultSlotDuration" integer DEFAULT 30 NOT NULL,
    "scheduleSource" public."ScheduleSource" DEFAULT 'INTERNAL'::public."ScheduleSource" NOT NULL,
    "gracePeriodMinutes" integer DEFAULT 15 NOT NULL,
    "minContactAttempts" integer DEFAULT 2 NOT NULL,
    "minContactIntervalMinutes" integer DEFAULT 5 NOT NULL,
    "autoNoShowEnabled" boolean DEFAULT false NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


ALTER TABLE public.hospital_booking_configs OWNER TO postgres;

--
-- Name: hospital_branches; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.hospital_branches (
    id text NOT NULL,
    "hospitalId" text NOT NULL,
    name text,
    address text NOT NULL,
    phone text,
    latitude double precision,
    longitude double precision,
    "isActive" boolean DEFAULT true NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL,
    "deletedAt" timestamp(3) without time zone
);


ALTER TABLE public.hospital_branches OWNER TO postgres;

--
-- Name: hospital_integration_configs; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.hospital_integration_configs (
    hospital_id text NOT NULL,
    endpoint_url text NOT NULL,
    auth_type text DEFAULT 'none'::text NOT NULL,
    created_at timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    updated_at timestamp(3) without time zone NOT NULL
);


ALTER TABLE public.hospital_integration_configs OWNER TO postgres;

--
-- Name: hospital_specialties; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.hospital_specialties (
    id text NOT NULL,
    "hospitalId" text NOT NULL,
    "specialtyId" text NOT NULL,
    "isActive" boolean DEFAULT true NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


ALTER TABLE public.hospital_specialties OWNER TO postgres;

--
-- Name: hospitals; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.hospitals (
    id text NOT NULL,
    name text NOT NULL,
    address text,
    city text,
    phone text,
    hotline text,
    "emergencyHotline" text,
    description text,
    "logoUrl" text,
    "coverImageUrl" text,
    images text[] DEFAULT ARRAY[]::text[],
    website text,
    email text,
    "operatingHours" text,
    "googleMapUrl" text,
    latitude double precision,
    longitude double precision,
    "establishedYear" integer,
    "bedCount" integer,
    type public."HospitalType" DEFAULT 'PUBLIC'::public."HospitalType" NOT NULL,
    status public."PartnershipStatus" DEFAULT 'ACTIVE'::public."PartnershipStatus" NOT NULL,
    rating double precision DEFAULT 0 NOT NULL,
    "reviewCount" integer DEFAULT 0 NOT NULL,
    hospital_code text,
    "externalId" text,
    source public."DataSource" DEFAULT 'MANUAL'::public."DataSource" NOT NULL,
    "isActive" boolean DEFAULT true NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL,
    "deletedAt" timestamp(3) without time zone
);


ALTER TABLE public.hospitals OWNER TO postgres;

--
-- Name: medical_encounters; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.medical_encounters (
    id text NOT NULL,
    "patientProfileId" text NOT NULL,
    "hospitalId" text NOT NULL,
    "appointmentId" text,
    "externalEncounterId" text,
    "encounterCode" text NOT NULL,
    "encounterDate" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "doctorName" text NOT NULL,
    "doctorTitle" text,
    "specialtyName" text NOT NULL,
    "chiefComplaint" text,
    "clinicalSummary" text,
    "physicalExamination" text,
    "organSystemsExam" jsonb,
    "specialtyExam" jsonb,
    "admissionSource" text,
    "admissionAt" timestamp(3) without time zone,
    "dischargeType" text,
    "treatmentDays" integer DEFAULT 1,
    "initialDiagnosis" text,
    "differentialDiagnosis" text,
    "treatmentPlan" text,
    "doctorNotes" text,
    conclusion text,
    "treatmentResult" text,
    "revisitDate" timestamp(3) without time zone,
    "prognosisNear" text,
    "prognosisFar" text,
    "careLevel" text,
    "dietaryRegimen" text,
    "departmentHeadName" text,
    "hospitalDirectorName" text,
    "digitalSignature" jsonb,
    status public."EncounterStatus" DEFAULT 'PUBLISHED'::public."EncounterStatus" NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


ALTER TABLE public.medical_encounters OWNER TO postgres;

--
-- Name: medical_passport_access_logs; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.medical_passport_access_logs (
    id text NOT NULL,
    "shareId" text NOT NULL,
    "ipAddress" text,
    "userAgent" text,
    "accessedAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public.medical_passport_access_logs OWNER TO postgres;

--
-- Name: medical_passport_shares; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.medical_passport_shares (
    id text NOT NULL,
    "passportId" text NOT NULL,
    "shareToken" text NOT NULL,
    "qrCode" text NOT NULL,
    "pinCode" text,
    "allowedSections" text[],
    "validUntil" timestamp(3) without time zone NOT NULL,
    "isActive" boolean DEFAULT true NOT NULL,
    "lastAccessedAt" timestamp(3) without time zone,
    "accessCount" integer DEFAULT 0 NOT NULL,
    "sharedWith" text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "revokedAt" timestamp(3) without time zone
);


ALTER TABLE public.medical_passport_shares OWNER TO postgres;

--
-- Name: medical_passports; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.medical_passports (
    id text NOT NULL,
    "userId" text NOT NULL,
    summary jsonb NOT NULL,
    version integer DEFAULT 1 NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


ALTER TABLE public.medical_passports OWNER TO postgres;

--
-- Name: medical_services; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.medical_services (
    id text NOT NULL,
    "hospitalId" text NOT NULL,
    "specialtyId" text,
    name text NOT NULL,
    description text,
    price numeric(65,30) DEFAULT 0 NOT NULL,
    duration integer DEFAULT 30 NOT NULL,
    "isActive" boolean DEFAULT true NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


ALTER TABLE public.medical_services OWNER TO postgres;

--
-- Name: notification_logs; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.notification_logs (
    id text NOT NULL,
    "appointmentId" text,
    "userId" text NOT NULL,
    type text NOT NULL,
    channel text NOT NULL,
    status text NOT NULL,
    "errorMessage" text,
    "sentAt" timestamp(3) without time zone,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public.notification_logs OWNER TO postgres;

--
-- Name: notifications; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.notifications (
    id text NOT NULL,
    "userId" text NOT NULL,
    title text NOT NULL,
    content text NOT NULL,
    type public."NotificationType" NOT NULL,
    "isRead" boolean DEFAULT false NOT NULL,
    "readAt" timestamp(3) without time zone,
    data jsonb,
    channel text,
    "externalId" text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


ALTER TABLE public.notifications OWNER TO postgres;

--
-- Name: observations; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.observations (
    id text NOT NULL,
    "encounterId" text NOT NULL,
    category public."ObservationCategory" DEFAULT 'VITAL_SIGNS'::public."ObservationCategory" NOT NULL,
    code text,
    name text NOT NULL,
    value text NOT NULL,
    unit text,
    "referenceRange" text,
    interpretation text,
    "observedAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


ALTER TABLE public.observations OWNER TO postgres;

--
-- Name: partner_requests; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.partner_requests (
    id text NOT NULL,
    type public."PartnerType" DEFAULT 'HOSPITAL'::public."PartnerType" NOT NULL,
    "contactName" text NOT NULL,
    "titleOrRole" text,
    phone text NOT NULL,
    email text NOT NULL,
    "hospitalName" text NOT NULL,
    specialty text,
    notes text,
    status public."PartnerRequestStatus" DEFAULT 'PENDING'::public."PartnerRequestStatus" NOT NULL,
    "adminNote" text,
    "approvalDocumentName" text,
    "approvalDocumentMimeType" text,
    "approvalDocumentData" text,
    "approvedAt" timestamp(3) without time zone,
    "createdHospitalId" text,
    "createdUserId" text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


ALTER TABLE public.partner_requests OWNER TO postgres;

--
-- Name: password_reset_challenges; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.password_reset_challenges (
    "userId" text NOT NULL,
    "otpHash" text,
    destination text NOT NULL,
    "expiresAt" timestamp(3) without time zone NOT NULL,
    "requestedAt" timestamp(3) without time zone NOT NULL,
    attempts integer DEFAULT 0 NOT NULL,
    "windowStart" timestamp(3) without time zone NOT NULL,
    "sendCount" integer DEFAULT 0 NOT NULL,
    "verificationTokenHash" text,
    "verificationExpiresAt" timestamp(3) without time zone
);


ALTER TABLE public.password_reset_challenges OWNER TO postgres;

--
-- Name: patient_consents; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.patient_consents (
    id text NOT NULL,
    "patientProfileId" text NOT NULL,
    "sourceHospitalId" text NOT NULL,
    "targetHospitalId" text NOT NULL,
    status public."ConsentStatus" DEFAULT 'GRANTED'::public."ConsentStatus" NOT NULL,
    "grantedAt" timestamp(3) without time zone,
    "expiresAt" timestamp(3) without time zone,
    "revokedAt" timestamp(3) without time zone,
    scope jsonb,
    purpose text DEFAULT 'TREATMENT'::text NOT NULL,
    "confirmedAt" timestamp(3) without time zone,
    "policyVersion" text DEFAULT 'novacare-consent-v1'::text NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


ALTER TABLE public.patient_consents OWNER TO postgres;

--
-- Name: patient_hospital_links; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.patient_hospital_links (
    id text NOT NULL,
    "patientProfileId" text NOT NULL,
    "hospitalId" text NOT NULL,
    "externalPatientId" text NOT NULL,
    "matchingStatus" public."MatchingStatus" DEFAULT 'MATCHED'::public."MatchingStatus" NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


ALTER TABLE public.patient_hospital_links OWNER TO postgres;

--
-- Name: patient_profiles; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.patient_profiles (
    id text NOT NULL,
    patient_code text,
    "userId" text NOT NULL,
    "fullName" text NOT NULL,
    gender public."Gender",
    "dateOfBirth" timestamp(3) without time zone,
    phone text,
    address text,
    relation text,
    "identityNumber" text,
    "healthInsurance" text,
    bhyt_initial_hospital_code text,
    bhyt_valid_from timestamp(3) without time zone,
    bhyt_valid_to timestamp(3) without time zone,
    province_code text,
    district_code text,
    ward_code text,
    blood_type text,
    ethnicity text DEFAULT 'Kinh'::text,
    nationality text DEFAULT 'Việt Nam'::text,
    occupation text,
    "guardianName" text,
    "familyMedicalHistory" text,
    "lifestyleRiskFactors" text,
    "currentMedications" text,
    "medicalHistory" text,
    allergies text,
    "emergencyContact" text,
    "emergencyPhone" text,
    "isDefault" boolean DEFAULT false NOT NULL,
    "isActive" boolean DEFAULT true NOT NULL,
    security_pin text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL,
    "deletedAt" timestamp(3) without time zone
);


ALTER TABLE public.patient_profiles OWNER TO postgres;

--
-- Name: payment_transactions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.payment_transactions (
    id text NOT NULL,
    "appointmentId" text NOT NULL,
    amount numeric(65,30) NOT NULL,
    "paymentMethod" public."PaymentMethod" NOT NULL,
    "transactionCode" text NOT NULL,
    status public."PaymentStatus" DEFAULT 'PENDING'::public."PaymentStatus" NOT NULL,
    "vnpResponseCode" text,
    "vnpTransactionNo" text,
    "callbackData" jsonb,
    "paidAt" timestamp(3) without time zone,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


ALTER TABLE public.payment_transactions OWNER TO postgres;

--
-- Name: pre_exam_questions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.pre_exam_questions (
    id text NOT NULL,
    "sessionId" text NOT NULL,
    question text NOT NULL,
    answer text,
    "order" integer NOT NULL,
    context jsonb
);


ALTER TABLE public.pre_exam_questions OWNER TO postgres;

--
-- Name: pre_exam_sessions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.pre_exam_sessions (
    id text NOT NULL,
    "userId" text NOT NULL,
    "patientProfileId" text,
    "appointmentId" text,
    source text DEFAULT 'SMARTPHONE_AI'::text NOT NULL,
    "schemaVersion" text,
    "catalogVersion" text,
    "inputRevision" text,
    status text DEFAULT 'IN_PROGRESS'::text NOT NULL,
    "startedAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "completedAt" timestamp(3) without time zone,
    "initialText" text,
    "voiceTranscript" text,
    "bodyDiagramData" jsonb,
    "imageAnalysis" jsonb,
    "uploadedFiles" text[],
    "structuredData" jsonb,
    recommendations jsonb,
    "riskLevel" text,
    "expiresAt" timestamp(3) without time zone NOT NULL
);


ALTER TABLE public.pre_exam_sessions OWNER TO postgres;

--
-- Name: prescription_items; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.prescription_items (
    id text NOT NULL,
    "prescriptionId" text NOT NULL,
    "drugName" text NOT NULL,
    active_ingredient_code text,
    dosage text NOT NULL,
    "usageInstruction" text NOT NULL,
    quantity integer NOT NULL,
    unit text,
    duration text,
    note text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


ALTER TABLE public.prescription_items OWNER TO postgres;

--
-- Name: prescriptions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.prescriptions (
    id text NOT NULL,
    "encounterId" text NOT NULL,
    "prescriptionCode" text NOT NULL,
    "prescribedAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    note text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


ALTER TABLE public.prescriptions OWNER TO postgres;

--
-- Name: refresh_tokens; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.refresh_tokens (
    id text NOT NULL,
    "userId" text NOT NULL,
    "tokenHash" text NOT NULL,
    "expiresAt" timestamp(3) without time zone NOT NULL,
    "deviceInfo" text,
    "ipAddress" text,
    "isRevoked" boolean DEFAULT false NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


ALTER TABLE public.refresh_tokens OWNER TO postgres;

--
-- Name: registration_otp_challenges; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.registration_otp_challenges (
    phone text NOT NULL,
    "otpHash" text,
    "expiresAt" timestamp(3) without time zone NOT NULL,
    "requestedAt" timestamp(3) without time zone NOT NULL,
    attempts integer DEFAULT 0 NOT NULL,
    "windowStart" timestamp(3) without time zone NOT NULL,
    "sendCount" integer DEFAULT 0 NOT NULL,
    "verificationTokenHash" text,
    "verificationExpiresAt" timestamp(3) without time zone
);


ALTER TABLE public.registration_otp_challenges OWNER TO postgres;

--
-- Name: review_criteria_scores; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.review_criteria_scores (
    id text NOT NULL,
    "reviewId" text NOT NULL,
    "doctorAttitude" integer,
    "doctorExplanation" integer,
    "doctorDedication" integer,
    "doctorCommunication" integer,
    "hospitalFacility" integer,
    "hospitalHygiene" integer,
    "hospitalReception" integer,
    "hospitalWaitingTime" integer,
    "hospitalStaffAttitude" integer
);


ALTER TABLE public.review_criteria_scores OWNER TO postgres;

--
-- Name: review_moderation_logs; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.review_moderation_logs (
    id text NOT NULL,
    "reviewId" text NOT NULL,
    "adminUserId" text,
    "previousStatus" public."ReviewStatus",
    "newStatus" public."ReviewStatus" NOT NULL,
    reason text,
    "snapshotContent" jsonb,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public.review_moderation_logs OWNER TO postgres;

--
-- Name: review_reports; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.review_reports (
    id text NOT NULL,
    "reviewId" text NOT NULL,
    "reporterId" text,
    reason public."ReportReason" NOT NULL,
    description text,
    "isResolved" boolean DEFAULT false NOT NULL,
    "resolvedAt" timestamp(3) without time zone,
    "resolvedBy" text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public.review_reports OWNER TO postgres;

--
-- Name: review_responses; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.review_responses (
    id text NOT NULL,
    "reviewId" text NOT NULL,
    "responderId" text NOT NULL,
    "responderRole" public."Role" NOT NULL,
    "responderName" text NOT NULL,
    "responseContent" text NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


ALTER TABLE public.review_responses OWNER TO postgres;

--
-- Name: reviews; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.reviews (
    id text NOT NULL,
    "appointmentId" text NOT NULL,
    "userId" text NOT NULL,
    "targetType" public."ReviewTargetType" NOT NULL,
    "doctorId" text,
    "hospitalId" text,
    rating integer NOT NULL,
    comment text NOT NULL,
    "isAnonymous" boolean DEFAULT false NOT NULL,
    status public."ReviewStatus" DEFAULT 'PENDING'::public."ReviewStatus" NOT NULL,
    "moderationReason" text,
    "moderatedBy" text,
    "moderatedAt" timestamp(3) without time zone,
    "editWindowUntil" timestamp(3) without time zone NOT NULL,
    "isEdited" boolean DEFAULT false NOT NULL,
    "editedAt" timestamp(3) without time zone,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


ALTER TABLE public.reviews OWNER TO postgres;

--
-- Name: schedule_exceptions; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.schedule_exceptions (
    id text NOT NULL,
    "doctorWorkplaceId" text NOT NULL,
    date date NOT NULL,
    "startTime" text,
    "endTime" text,
    "exceptionType" public."ScheduleExceptionType" NOT NULL,
    reason text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


ALTER TABLE public.schedule_exceptions OWNER TO postgres;

--
-- Name: screening_media; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.screening_media (
    id text NOT NULL,
    "sessionId" text NOT NULL,
    type text NOT NULL,
    "storageKey" text NOT NULL,
    "mimeType" text NOT NULL,
    "sizeBytes" integer NOT NULL,
    "durationMs" integer,
    "scriptId" text DEFAULT 'DEFAULT_VOICE_SAMPLE'::text,
    "processingStatus" text DEFAULT 'PROCESSING'::text NOT NULL,
    transcript text,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL
);


ALTER TABLE public.screening_media OWNER TO postgres;

--
-- Name: specialties; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.specialties (
    id text NOT NULL,
    name text NOT NULL,
    description text,
    icon text,
    "coverImageUrl" text,
    "isActive" boolean DEFAULT true NOT NULL,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL
);


ALTER TABLE public.specialties OWNER TO postgres;

--
-- Name: users; Type: TABLE; Schema: public; Owner: postgres
--

CREATE TABLE public.users (
    "authVersion" integer DEFAULT 0 NOT NULL,
    id text NOT NULL,
    email text,
    phone text,
    "passwordHash" text NOT NULL,
    "fullName" text NOT NULL,
    role public."Role" DEFAULT 'PATIENT'::public."Role" NOT NULL,
    "isActive" boolean DEFAULT true NOT NULL,
    "lastLoginAt" timestamp(3) without time zone,
    "createdAt" timestamp(3) without time zone DEFAULT CURRENT_TIMESTAMP NOT NULL,
    "updatedAt" timestamp(3) without time zone NOT NULL,
    "deletedAt" timestamp(3) without time zone,
    "resetPasswordToken" text,
    "resetPasswordExpiresAt" timestamp(3) without time zone,
    "activationToken" text,
    "activationExpiresAt" timestamp(3) without time zone,
    "otpCode" text,
    "otpExpiresAt" timestamp(3) without time zone,
    "otpVerified" boolean DEFAULT false NOT NULL,
    "hospitalId" text
);


ALTER TABLE public.users OWNER TO postgres;

--
-- Name: after_hours_specialty_configs after_hours_specialty_configs_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.after_hours_specialty_configs
    ADD CONSTRAINT after_hours_specialty_configs_pkey PRIMARY KEY (id);


--
-- Name: appointment_contact_logs appointment_contact_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.appointment_contact_logs
    ADD CONSTRAINT appointment_contact_logs_pkey PRIMARY KEY (id);


--
-- Name: appointment_slot_bookings appointment_slot_bookings_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.appointment_slot_bookings
    ADD CONSTRAINT appointment_slot_bookings_pkey PRIMARY KEY (id);


--
-- Name: appointment_slots appointment_slots_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.appointment_slots
    ADD CONSTRAINT appointment_slots_pkey PRIMARY KEY (id);


--
-- Name: appointment_status_histories appointment_status_histories_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.appointment_status_histories
    ADD CONSTRAINT appointment_status_histories_pkey PRIMARY KEY (id);


--
-- Name: appointments appointments_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.appointments
    ADD CONSTRAINT appointments_pkey PRIMARY KEY (id);


--
-- Name: audit_logs audit_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.audit_logs
    ADD CONSTRAINT audit_logs_pkey PRIMARY KEY (id);


--
-- Name: clinic_room_sessions clinic_room_sessions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.clinic_room_sessions
    ADD CONSTRAINT clinic_room_sessions_pkey PRIMARY KEY (id);


--
-- Name: clinic_rooms clinic_rooms_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.clinic_rooms
    ADD CONSTRAINT clinic_rooms_pkey PRIMARY KEY (id);


--
-- Name: consultation_attachments consultation_attachments_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.consultation_attachments
    ADD CONSTRAINT consultation_attachments_pkey PRIMARY KEY (id);


--
-- Name: consultation_messages consultation_messages_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.consultation_messages
    ADD CONSTRAINT consultation_messages_pkey PRIMARY KEY (id);


--
-- Name: consultation_sessions consultation_sessions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.consultation_sessions
    ADD CONSTRAINT consultation_sessions_pkey PRIMARY KEY (id);


--
-- Name: device_tokens device_tokens_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.device_tokens
    ADD CONSTRAINT device_tokens_pkey PRIMARY KEY (id);


--
-- Name: diagnoses diagnoses_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.diagnoses
    ADD CONSTRAINT diagnoses_pkey PRIMARY KEY (id);


--
-- Name: doctor_schedule_services doctor_schedule_services_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.doctor_schedule_services
    ADD CONSTRAINT doctor_schedule_services_pkey PRIMARY KEY (id);


--
-- Name: doctor_schedules doctor_schedules_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.doctor_schedules
    ADD CONSTRAINT doctor_schedules_pkey PRIMARY KEY (id);


--
-- Name: doctor_workplaces doctor_workplaces_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.doctor_workplaces
    ADD CONSTRAINT doctor_workplaces_pkey PRIMARY KEY (id);


--
-- Name: doctors doctors_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.doctors
    ADD CONSTRAINT doctors_pkey PRIMARY KEY (id);


--
-- Name: health_packages health_packages_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.health_packages
    ADD CONSTRAINT health_packages_pkey PRIMARY KEY (id);


--
-- Name: hospital_booking_configs hospital_booking_configs_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.hospital_booking_configs
    ADD CONSTRAINT hospital_booking_configs_pkey PRIMARY KEY (id);


--
-- Name: hospital_branches hospital_branches_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.hospital_branches
    ADD CONSTRAINT hospital_branches_pkey PRIMARY KEY (id);


--
-- Name: hospital_integration_configs hospital_integration_configs_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.hospital_integration_configs
    ADD CONSTRAINT hospital_integration_configs_pkey PRIMARY KEY (hospital_id);


--
-- Name: hospital_specialties hospital_specialties_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.hospital_specialties
    ADD CONSTRAINT hospital_specialties_pkey PRIMARY KEY (id);


--
-- Name: hospitals hospitals_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.hospitals
    ADD CONSTRAINT hospitals_pkey PRIMARY KEY (id);


--
-- Name: medical_encounters medical_encounters_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.medical_encounters
    ADD CONSTRAINT medical_encounters_pkey PRIMARY KEY (id);


--
-- Name: medical_passport_access_logs medical_passport_access_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.medical_passport_access_logs
    ADD CONSTRAINT medical_passport_access_logs_pkey PRIMARY KEY (id);


--
-- Name: medical_passport_shares medical_passport_shares_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.medical_passport_shares
    ADD CONSTRAINT medical_passport_shares_pkey PRIMARY KEY (id);


--
-- Name: medical_passports medical_passports_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.medical_passports
    ADD CONSTRAINT medical_passports_pkey PRIMARY KEY (id);


--
-- Name: medical_services medical_services_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.medical_services
    ADD CONSTRAINT medical_services_pkey PRIMARY KEY (id);


--
-- Name: notification_logs notification_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notification_logs
    ADD CONSTRAINT notification_logs_pkey PRIMARY KEY (id);


--
-- Name: notifications notifications_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT notifications_pkey PRIMARY KEY (id);


--
-- Name: observations observations_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.observations
    ADD CONSTRAINT observations_pkey PRIMARY KEY (id);


--
-- Name: partner_requests partner_requests_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.partner_requests
    ADD CONSTRAINT partner_requests_pkey PRIMARY KEY (id);


--
-- Name: password_reset_challenges password_reset_challenges_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.password_reset_challenges
    ADD CONSTRAINT password_reset_challenges_pkey PRIMARY KEY ("userId");


--
-- Name: patient_consents patient_consents_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.patient_consents
    ADD CONSTRAINT patient_consents_pkey PRIMARY KEY (id);


--
-- Name: patient_hospital_links patient_hospital_links_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.patient_hospital_links
    ADD CONSTRAINT patient_hospital_links_pkey PRIMARY KEY (id);


--
-- Name: patient_profiles patient_profiles_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.patient_profiles
    ADD CONSTRAINT patient_profiles_pkey PRIMARY KEY (id);


--
-- Name: payment_transactions payment_transactions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.payment_transactions
    ADD CONSTRAINT payment_transactions_pkey PRIMARY KEY (id);


--
-- Name: pre_exam_questions pre_exam_questions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.pre_exam_questions
    ADD CONSTRAINT pre_exam_questions_pkey PRIMARY KEY (id);


--
-- Name: pre_exam_sessions pre_exam_sessions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.pre_exam_sessions
    ADD CONSTRAINT pre_exam_sessions_pkey PRIMARY KEY (id);


--
-- Name: prescription_items prescription_items_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.prescription_items
    ADD CONSTRAINT prescription_items_pkey PRIMARY KEY (id);


--
-- Name: prescriptions prescriptions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.prescriptions
    ADD CONSTRAINT prescriptions_pkey PRIMARY KEY (id);


--
-- Name: refresh_tokens refresh_tokens_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT refresh_tokens_pkey PRIMARY KEY (id);


--
-- Name: registration_otp_challenges registration_otp_challenges_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.registration_otp_challenges
    ADD CONSTRAINT registration_otp_challenges_pkey PRIMARY KEY (phone);


--
-- Name: review_criteria_scores review_criteria_scores_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.review_criteria_scores
    ADD CONSTRAINT review_criteria_scores_pkey PRIMARY KEY (id);


--
-- Name: review_moderation_logs review_moderation_logs_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.review_moderation_logs
    ADD CONSTRAINT review_moderation_logs_pkey PRIMARY KEY (id);


--
-- Name: review_reports review_reports_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.review_reports
    ADD CONSTRAINT review_reports_pkey PRIMARY KEY (id);


--
-- Name: review_responses review_responses_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.review_responses
    ADD CONSTRAINT review_responses_pkey PRIMARY KEY (id);


--
-- Name: reviews reviews_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.reviews
    ADD CONSTRAINT reviews_pkey PRIMARY KEY (id);


--
-- Name: schedule_exceptions schedule_exceptions_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.schedule_exceptions
    ADD CONSTRAINT schedule_exceptions_pkey PRIMARY KEY (id);


--
-- Name: screening_media screening_media_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.screening_media
    ADD CONSTRAINT screening_media_pkey PRIMARY KEY (id);


--
-- Name: specialties specialties_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.specialties
    ADD CONSTRAINT specialties_pkey PRIMARY KEY (id);


--
-- Name: users users_pkey; Type: CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT users_pkey PRIMARY KEY (id);


--
-- Name: after_hours_specialty_configs_hospitalId_isActive_idx; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "after_hours_specialty_configs_hospitalId_isActive_idx" ON public.after_hours_specialty_configs USING btree ("hospitalId", "isActive");


--
-- Name: after_hours_specialty_configs_hospitalId_specialtyId_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "after_hours_specialty_configs_hospitalId_specialtyId_key" ON public.after_hours_specialty_configs USING btree ("hospitalId", "specialtyId");


--
-- Name: appointment_contact_logs_appointmentId_idx; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "appointment_contact_logs_appointmentId_idx" ON public.appointment_contact_logs USING btree ("appointmentId");


--
-- Name: appointment_slot_bookings_appointmentId_slotId_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "appointment_slot_bookings_appointmentId_slotId_key" ON public.appointment_slot_bookings USING btree ("appointmentId", "slotId");


--
-- Name: appointment_slot_bookings_slotId_idx; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "appointment_slot_bookings_slotId_idx" ON public.appointment_slot_bookings USING btree ("slotId");


--
-- Name: appointment_slots_doctorWorkplaceId_startTime_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "appointment_slots_doctorWorkplaceId_startTime_key" ON public.appointment_slots USING btree ("doctorWorkplaceId", "startTime");


--
-- Name: appointment_slots_doctorWorkplaceId_status_idx; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "appointment_slots_doctorWorkplaceId_status_idx" ON public.appointment_slots USING btree ("doctorWorkplaceId", status);


--
-- Name: appointments_bookingCode_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "appointments_bookingCode_key" ON public.appointments USING btree ("bookingCode");


--
-- Name: appointments_idempotencyKey_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "appointments_idempotencyKey_key" ON public.appointments USING btree ("idempotencyKey");


--
-- Name: clinic_room_sessions_roomId_mode_idx; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "clinic_room_sessions_roomId_mode_idx" ON public.clinic_room_sessions USING btree ("roomId", mode);


--
-- Name: clinic_room_sessions_slotId_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "clinic_room_sessions_slotId_key" ON public.clinic_room_sessions USING btree ("slotId");


--
-- Name: clinic_rooms_hospitalId_code_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "clinic_rooms_hospitalId_code_key" ON public.clinic_rooms USING btree ("hospitalId", code);


--
-- Name: consultation_attachments_consultationId_createdAt_idx; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "consultation_attachments_consultationId_createdAt_idx" ON public.consultation_attachments USING btree ("consultationId", "createdAt");


--
-- Name: consultation_messages_consultationId_createdAt_idx; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "consultation_messages_consultationId_createdAt_idx" ON public.consultation_messages USING btree ("consultationId", "createdAt");


--
-- Name: consultation_messages_senderUserId_clientMessageId_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "consultation_messages_senderUserId_clientMessageId_key" ON public.consultation_messages USING btree ("senderUserId", "clientMessageId");


--
-- Name: consultation_sessions_appointmentId_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "consultation_sessions_appointmentId_key" ON public.consultation_sessions USING btree ("appointmentId");


--
-- Name: consultation_sessions_createdByUserId_updatedAt_idx; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "consultation_sessions_createdByUserId_updatedAt_idx" ON public.consultation_sessions USING btree ("createdByUserId", "updatedAt");


--
-- Name: consultation_sessions_doctorId_status_scheduledStartAt_idx; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "consultation_sessions_doctorId_status_scheduledStartAt_idx" ON public.consultation_sessions USING btree ("doctorId", status, "scheduledStartAt");


--
-- Name: consultation_sessions_idempotencyKey_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "consultation_sessions_idempotencyKey_key" ON public.consultation_sessions USING btree ("idempotencyKey");


--
-- Name: consultation_sessions_patientProfileId_updatedAt_idx; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "consultation_sessions_patientProfileId_updatedAt_idx" ON public.consultation_sessions USING btree ("patientProfileId", "updatedAt");


--
-- Name: device_tokens_deviceToken_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "device_tokens_deviceToken_key" ON public.device_tokens USING btree ("deviceToken");


--
-- Name: doctor_schedule_services_medicalServiceId_idx; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "doctor_schedule_services_medicalServiceId_idx" ON public.doctor_schedule_services USING btree ("medicalServiceId");


--
-- Name: doctor_schedule_services_scheduleId_medicalServiceId_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "doctor_schedule_services_scheduleId_medicalServiceId_key" ON public.doctor_schedule_services USING btree ("scheduleId", "medicalServiceId");


--
-- Name: doctor_schedules_doctorWorkplaceId_dayOfWeek_idx; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "doctor_schedules_doctorWorkplaceId_dayOfWeek_idx" ON public.doctor_schedules USING btree ("doctorWorkplaceId", "dayOfWeek");


--
-- Name: doctor_workplaces_doctorId_hospitalId_specialtyId_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "doctor_workplaces_doctorId_hospitalId_specialtyId_key" ON public.doctor_workplaces USING btree ("doctorId", "hospitalId", "specialtyId");


--
-- Name: doctors_externalId_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "doctors_externalId_key" ON public.doctors USING btree ("externalId");


--
-- Name: doctors_userId_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "doctors_userId_key" ON public.doctors USING btree ("userId");


--
-- Name: hospital_booking_configs_hospitalId_bookingType_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "hospital_booking_configs_hospitalId_bookingType_key" ON public.hospital_booking_configs USING btree ("hospitalId", "bookingType");


--
-- Name: hospital_booking_configs_hospitalId_idx; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "hospital_booking_configs_hospitalId_idx" ON public.hospital_booking_configs USING btree ("hospitalId");


--
-- Name: hospital_specialties_hospitalId_specialtyId_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "hospital_specialties_hospitalId_specialtyId_key" ON public.hospital_specialties USING btree ("hospitalId", "specialtyId");


--
-- Name: hospitals_externalId_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "hospitals_externalId_key" ON public.hospitals USING btree ("externalId");


--
-- Name: hospitals_name_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX hospitals_name_key ON public.hospitals USING btree (name);


--
-- Name: medical_encounters_appointmentId_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "medical_encounters_appointmentId_key" ON public.medical_encounters USING btree ("appointmentId");


--
-- Name: medical_encounters_encounterCode_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "medical_encounters_encounterCode_key" ON public.medical_encounters USING btree ("encounterCode");


--
-- Name: medical_passport_shares_qrCode_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "medical_passport_shares_qrCode_key" ON public.medical_passport_shares USING btree ("qrCode");


--
-- Name: medical_passport_shares_shareToken_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "medical_passport_shares_shareToken_key" ON public.medical_passport_shares USING btree ("shareToken");


--
-- Name: medical_passports_userId_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "medical_passports_userId_key" ON public.medical_passports USING btree ("userId");


--
-- Name: patient_consents_patientProfileId_sourceHospitalId_targetHo_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "patient_consents_patientProfileId_sourceHospitalId_targetHo_key" ON public.patient_consents USING btree ("patientProfileId", "sourceHospitalId", "targetHospitalId");


--
-- Name: patient_hospital_links_hospitalId_externalPatientId_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "patient_hospital_links_hospitalId_externalPatientId_key" ON public.patient_hospital_links USING btree ("hospitalId", "externalPatientId");


--
-- Name: patient_hospital_links_patientProfileId_hospitalId_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "patient_hospital_links_patientProfileId_hospitalId_key" ON public.patient_hospital_links USING btree ("patientProfileId", "hospitalId");


--
-- Name: patient_profiles_identityNumber_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "patient_profiles_identityNumber_key" ON public.patient_profiles USING btree ("identityNumber");


--
-- Name: patient_profiles_patient_code_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX patient_profiles_patient_code_key ON public.patient_profiles USING btree (patient_code);


--
-- Name: payment_transactions_appointmentId_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "payment_transactions_appointmentId_key" ON public.payment_transactions USING btree ("appointmentId");


--
-- Name: payment_transactions_transactionCode_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "payment_transactions_transactionCode_key" ON public.payment_transactions USING btree ("transactionCode");


--
-- Name: pre_exam_sessions_appointmentId_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "pre_exam_sessions_appointmentId_key" ON public.pre_exam_sessions USING btree ("appointmentId");


--
-- Name: pre_exam_sessions_patientProfileId_idx; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "pre_exam_sessions_patientProfileId_idx" ON public.pre_exam_sessions USING btree ("patientProfileId");


--
-- Name: pre_exam_sessions_userId_status_idx; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "pre_exam_sessions_userId_status_idx" ON public.pre_exam_sessions USING btree ("userId", status);


--
-- Name: prescriptions_encounterId_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "prescriptions_encounterId_key" ON public.prescriptions USING btree ("encounterId");


--
-- Name: prescriptions_prescriptionCode_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "prescriptions_prescriptionCode_key" ON public.prescriptions USING btree ("prescriptionCode");


--
-- Name: refresh_tokens_tokenHash_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "refresh_tokens_tokenHash_key" ON public.refresh_tokens USING btree ("tokenHash");


--
-- Name: refresh_tokens_userId_deviceInfo_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "refresh_tokens_userId_deviceInfo_key" ON public.refresh_tokens USING btree ("userId", "deviceInfo");


--
-- Name: review_criteria_scores_reviewId_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "review_criteria_scores_reviewId_key" ON public.review_criteria_scores USING btree ("reviewId");


--
-- Name: review_responses_reviewId_responderId_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "review_responses_reviewId_responderId_key" ON public.review_responses USING btree ("reviewId", "responderId");


--
-- Name: reviews_appointmentId_targetType_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "reviews_appointmentId_targetType_key" ON public.reviews USING btree ("appointmentId", "targetType");


--
-- Name: reviews_doctorId_status_idx; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "reviews_doctorId_status_idx" ON public.reviews USING btree ("doctorId", status);


--
-- Name: reviews_hospitalId_status_idx; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "reviews_hospitalId_status_idx" ON public.reviews USING btree ("hospitalId", status);


--
-- Name: reviews_userId_createdAt_idx; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "reviews_userId_createdAt_idx" ON public.reviews USING btree ("userId", "createdAt");


--
-- Name: schedule_exceptions_doctorWorkplaceId_date_idx; Type: INDEX; Schema: public; Owner: postgres
--

CREATE INDEX "schedule_exceptions_doctorWorkplaceId_date_idx" ON public.schedule_exceptions USING btree ("doctorWorkplaceId", date);


--
-- Name: specialties_name_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX specialties_name_key ON public.specialties USING btree (name);


--
-- Name: users_activationToken_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "users_activationToken_key" ON public.users USING btree ("activationToken");


--
-- Name: users_email_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX users_email_key ON public.users USING btree (email);


--
-- Name: users_phone_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX users_phone_key ON public.users USING btree (phone);


--
-- Name: users_resetPasswordToken_key; Type: INDEX; Schema: public; Owner: postgres
--

CREATE UNIQUE INDEX "users_resetPasswordToken_key" ON public.users USING btree ("resetPasswordToken");


--
-- Name: after_hours_specialty_configs after_hours_specialty_configs_hospitalId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.after_hours_specialty_configs
    ADD CONSTRAINT "after_hours_specialty_configs_hospitalId_fkey" FOREIGN KEY ("hospitalId") REFERENCES public.hospitals(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: after_hours_specialty_configs after_hours_specialty_configs_specialtyId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.after_hours_specialty_configs
    ADD CONSTRAINT "after_hours_specialty_configs_specialtyId_fkey" FOREIGN KEY ("specialtyId") REFERENCES public.specialties(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: appointment_contact_logs appointment_contact_logs_appointmentId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.appointment_contact_logs
    ADD CONSTRAINT "appointment_contact_logs_appointmentId_fkey" FOREIGN KEY ("appointmentId") REFERENCES public.appointments(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: appointment_slot_bookings appointment_slot_bookings_appointmentId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.appointment_slot_bookings
    ADD CONSTRAINT "appointment_slot_bookings_appointmentId_fkey" FOREIGN KEY ("appointmentId") REFERENCES public.appointments(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: appointment_slot_bookings appointment_slot_bookings_slotId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.appointment_slot_bookings
    ADD CONSTRAINT "appointment_slot_bookings_slotId_fkey" FOREIGN KEY ("slotId") REFERENCES public.appointment_slots(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: appointment_slots appointment_slots_doctorWorkplaceId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.appointment_slots
    ADD CONSTRAINT "appointment_slots_doctorWorkplaceId_fkey" FOREIGN KEY ("doctorWorkplaceId") REFERENCES public.doctor_workplaces(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: appointment_status_histories appointment_status_histories_appointmentId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.appointment_status_histories
    ADD CONSTRAINT "appointment_status_histories_appointmentId_fkey" FOREIGN KEY ("appointmentId") REFERENCES public.appointments(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: appointments appointments_medicalServiceId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.appointments
    ADD CONSTRAINT "appointments_medicalServiceId_fkey" FOREIGN KEY ("medicalServiceId") REFERENCES public.medical_services(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: appointments appointments_patientProfileId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.appointments
    ADD CONSTRAINT "appointments_patientProfileId_fkey" FOREIGN KEY ("patientProfileId") REFERENCES public.patient_profiles(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: appointments appointments_slotId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.appointments
    ADD CONSTRAINT "appointments_slotId_fkey" FOREIGN KEY ("slotId") REFERENCES public.appointment_slots(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: appointments appointments_userId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.appointments
    ADD CONSTRAINT "appointments_userId_fkey" FOREIGN KEY ("userId") REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: audit_logs audit_logs_userId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.audit_logs
    ADD CONSTRAINT "audit_logs_userId_fkey" FOREIGN KEY ("userId") REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: clinic_room_sessions clinic_room_sessions_medicalServiceId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.clinic_room_sessions
    ADD CONSTRAINT "clinic_room_sessions_medicalServiceId_fkey" FOREIGN KEY ("medicalServiceId") REFERENCES public.medical_services(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: clinic_room_sessions clinic_room_sessions_roomId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.clinic_room_sessions
    ADD CONSTRAINT "clinic_room_sessions_roomId_fkey" FOREIGN KEY ("roomId") REFERENCES public.clinic_rooms(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: clinic_room_sessions clinic_room_sessions_slotId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.clinic_room_sessions
    ADD CONSTRAINT "clinic_room_sessions_slotId_fkey" FOREIGN KEY ("slotId") REFERENCES public.appointment_slots(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: consultation_attachments consultation_attachments_consultationId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.consultation_attachments
    ADD CONSTRAINT "consultation_attachments_consultationId_fkey" FOREIGN KEY ("consultationId") REFERENCES public.consultation_sessions(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: consultation_attachments consultation_attachments_messageId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.consultation_attachments
    ADD CONSTRAINT "consultation_attachments_messageId_fkey" FOREIGN KEY ("messageId") REFERENCES public.consultation_messages(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: consultation_attachments consultation_attachments_uploadedByUserId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.consultation_attachments
    ADD CONSTRAINT "consultation_attachments_uploadedByUserId_fkey" FOREIGN KEY ("uploadedByUserId") REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: consultation_messages consultation_messages_consultationId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.consultation_messages
    ADD CONSTRAINT "consultation_messages_consultationId_fkey" FOREIGN KEY ("consultationId") REFERENCES public.consultation_sessions(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: consultation_messages consultation_messages_senderUserId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.consultation_messages
    ADD CONSTRAINT "consultation_messages_senderUserId_fkey" FOREIGN KEY ("senderUserId") REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: consultation_sessions consultation_sessions_appointmentId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.consultation_sessions
    ADD CONSTRAINT "consultation_sessions_appointmentId_fkey" FOREIGN KEY ("appointmentId") REFERENCES public.appointments(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: consultation_sessions consultation_sessions_createdByUserId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.consultation_sessions
    ADD CONSTRAINT "consultation_sessions_createdByUserId_fkey" FOREIGN KEY ("createdByUserId") REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: consultation_sessions consultation_sessions_doctorId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.consultation_sessions
    ADD CONSTRAINT "consultation_sessions_doctorId_fkey" FOREIGN KEY ("doctorId") REFERENCES public.doctors(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: consultation_sessions consultation_sessions_doctorWorkplaceId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.consultation_sessions
    ADD CONSTRAINT "consultation_sessions_doctorWorkplaceId_fkey" FOREIGN KEY ("doctorWorkplaceId") REFERENCES public.doctor_workplaces(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: consultation_sessions consultation_sessions_patientProfileId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.consultation_sessions
    ADD CONSTRAINT "consultation_sessions_patientProfileId_fkey" FOREIGN KEY ("patientProfileId") REFERENCES public.patient_profiles(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: consultation_sessions consultation_sessions_specialtyId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.consultation_sessions
    ADD CONSTRAINT "consultation_sessions_specialtyId_fkey" FOREIGN KEY ("specialtyId") REFERENCES public.specialties(id) ON UPDATE CASCADE ON DELETE RESTRICT;


--
-- Name: device_tokens device_tokens_userId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.device_tokens
    ADD CONSTRAINT "device_tokens_userId_fkey" FOREIGN KEY ("userId") REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: diagnoses diagnoses_encounterId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.diagnoses
    ADD CONSTRAINT "diagnoses_encounterId_fkey" FOREIGN KEY ("encounterId") REFERENCES public.medical_encounters(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: doctor_schedule_services doctor_schedule_services_medicalServiceId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.doctor_schedule_services
    ADD CONSTRAINT "doctor_schedule_services_medicalServiceId_fkey" FOREIGN KEY ("medicalServiceId") REFERENCES public.medical_services(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: doctor_schedule_services doctor_schedule_services_scheduleId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.doctor_schedule_services
    ADD CONSTRAINT "doctor_schedule_services_scheduleId_fkey" FOREIGN KEY ("scheduleId") REFERENCES public.doctor_schedules(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: doctor_schedules doctor_schedules_doctorWorkplaceId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.doctor_schedules
    ADD CONSTRAINT "doctor_schedules_doctorWorkplaceId_fkey" FOREIGN KEY ("doctorWorkplaceId") REFERENCES public.doctor_workplaces(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: doctor_workplaces doctor_workplaces_branchId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.doctor_workplaces
    ADD CONSTRAINT "doctor_workplaces_branchId_fkey" FOREIGN KEY ("branchId") REFERENCES public.hospital_branches(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: doctor_workplaces doctor_workplaces_doctorId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.doctor_workplaces
    ADD CONSTRAINT "doctor_workplaces_doctorId_fkey" FOREIGN KEY ("doctorId") REFERENCES public.doctors(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: doctor_workplaces doctor_workplaces_hospitalId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.doctor_workplaces
    ADD CONSTRAINT "doctor_workplaces_hospitalId_fkey" FOREIGN KEY ("hospitalId") REFERENCES public.hospitals(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: doctor_workplaces doctor_workplaces_specialtyId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.doctor_workplaces
    ADD CONSTRAINT "doctor_workplaces_specialtyId_fkey" FOREIGN KEY ("specialtyId") REFERENCES public.specialties(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: doctors doctors_userId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.doctors
    ADD CONSTRAINT "doctors_userId_fkey" FOREIGN KEY ("userId") REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: health_packages health_packages_hospitalId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.health_packages
    ADD CONSTRAINT "health_packages_hospitalId_fkey" FOREIGN KEY ("hospitalId") REFERENCES public.hospitals(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: health_packages health_packages_specialtyId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.health_packages
    ADD CONSTRAINT "health_packages_specialtyId_fkey" FOREIGN KEY ("specialtyId") REFERENCES public.specialties(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: hospital_booking_configs hospital_booking_configs_hospitalId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.hospital_booking_configs
    ADD CONSTRAINT "hospital_booking_configs_hospitalId_fkey" FOREIGN KEY ("hospitalId") REFERENCES public.hospitals(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: hospital_branches hospital_branches_hospitalId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.hospital_branches
    ADD CONSTRAINT "hospital_branches_hospitalId_fkey" FOREIGN KEY ("hospitalId") REFERENCES public.hospitals(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: hospital_integration_configs hospital_integration_configs_hospital_id_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.hospital_integration_configs
    ADD CONSTRAINT hospital_integration_configs_hospital_id_fkey FOREIGN KEY (hospital_id) REFERENCES public.hospitals(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: hospital_specialties hospital_specialties_hospitalId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.hospital_specialties
    ADD CONSTRAINT "hospital_specialties_hospitalId_fkey" FOREIGN KEY ("hospitalId") REFERENCES public.hospitals(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: hospital_specialties hospital_specialties_specialtyId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.hospital_specialties
    ADD CONSTRAINT "hospital_specialties_specialtyId_fkey" FOREIGN KEY ("specialtyId") REFERENCES public.specialties(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: medical_encounters medical_encounters_appointmentId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.medical_encounters
    ADD CONSTRAINT "medical_encounters_appointmentId_fkey" FOREIGN KEY ("appointmentId") REFERENCES public.appointments(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: medical_encounters medical_encounters_hospitalId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.medical_encounters
    ADD CONSTRAINT "medical_encounters_hospitalId_fkey" FOREIGN KEY ("hospitalId") REFERENCES public.hospitals(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: medical_encounters medical_encounters_patientProfileId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.medical_encounters
    ADD CONSTRAINT "medical_encounters_patientProfileId_fkey" FOREIGN KEY ("patientProfileId") REFERENCES public.patient_profiles(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: medical_passport_access_logs medical_passport_access_logs_shareId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.medical_passport_access_logs
    ADD CONSTRAINT "medical_passport_access_logs_shareId_fkey" FOREIGN KEY ("shareId") REFERENCES public.medical_passport_shares(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: medical_passport_shares medical_passport_shares_passportId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.medical_passport_shares
    ADD CONSTRAINT "medical_passport_shares_passportId_fkey" FOREIGN KEY ("passportId") REFERENCES public.medical_passports(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: medical_passports medical_passports_userId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.medical_passports
    ADD CONSTRAINT "medical_passports_userId_fkey" FOREIGN KEY ("userId") REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: medical_services medical_services_hospitalId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.medical_services
    ADD CONSTRAINT "medical_services_hospitalId_fkey" FOREIGN KEY ("hospitalId") REFERENCES public.hospitals(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: medical_services medical_services_specialtyId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.medical_services
    ADD CONSTRAINT "medical_services_specialtyId_fkey" FOREIGN KEY ("specialtyId") REFERENCES public.specialties(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: notifications notifications_userId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.notifications
    ADD CONSTRAINT "notifications_userId_fkey" FOREIGN KEY ("userId") REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: observations observations_encounterId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.observations
    ADD CONSTRAINT "observations_encounterId_fkey" FOREIGN KEY ("encounterId") REFERENCES public.medical_encounters(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: patient_consents patient_consents_patientProfileId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.patient_consents
    ADD CONSTRAINT "patient_consents_patientProfileId_fkey" FOREIGN KEY ("patientProfileId") REFERENCES public.patient_profiles(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: patient_consents patient_consents_sourceHospitalId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.patient_consents
    ADD CONSTRAINT "patient_consents_sourceHospitalId_fkey" FOREIGN KEY ("sourceHospitalId") REFERENCES public.hospitals(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: patient_consents patient_consents_targetHospitalId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.patient_consents
    ADD CONSTRAINT "patient_consents_targetHospitalId_fkey" FOREIGN KEY ("targetHospitalId") REFERENCES public.hospitals(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: patient_hospital_links patient_hospital_links_hospitalId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.patient_hospital_links
    ADD CONSTRAINT "patient_hospital_links_hospitalId_fkey" FOREIGN KEY ("hospitalId") REFERENCES public.hospitals(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: patient_hospital_links patient_hospital_links_patientProfileId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.patient_hospital_links
    ADD CONSTRAINT "patient_hospital_links_patientProfileId_fkey" FOREIGN KEY ("patientProfileId") REFERENCES public.patient_profiles(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: patient_profiles patient_profiles_userId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.patient_profiles
    ADD CONSTRAINT "patient_profiles_userId_fkey" FOREIGN KEY ("userId") REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: payment_transactions payment_transactions_appointmentId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.payment_transactions
    ADD CONSTRAINT "payment_transactions_appointmentId_fkey" FOREIGN KEY ("appointmentId") REFERENCES public.appointments(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: pre_exam_questions pre_exam_questions_sessionId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.pre_exam_questions
    ADD CONSTRAINT "pre_exam_questions_sessionId_fkey" FOREIGN KEY ("sessionId") REFERENCES public.pre_exam_sessions(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: pre_exam_sessions pre_exam_sessions_appointmentId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.pre_exam_sessions
    ADD CONSTRAINT "pre_exam_sessions_appointmentId_fkey" FOREIGN KEY ("appointmentId") REFERENCES public.appointments(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: pre_exam_sessions pre_exam_sessions_patientProfileId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.pre_exam_sessions
    ADD CONSTRAINT "pre_exam_sessions_patientProfileId_fkey" FOREIGN KEY ("patientProfileId") REFERENCES public.patient_profiles(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: pre_exam_sessions pre_exam_sessions_userId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.pre_exam_sessions
    ADD CONSTRAINT "pre_exam_sessions_userId_fkey" FOREIGN KEY ("userId") REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: prescription_items prescription_items_prescriptionId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.prescription_items
    ADD CONSTRAINT "prescription_items_prescriptionId_fkey" FOREIGN KEY ("prescriptionId") REFERENCES public.prescriptions(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: prescriptions prescriptions_encounterId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.prescriptions
    ADD CONSTRAINT "prescriptions_encounterId_fkey" FOREIGN KEY ("encounterId") REFERENCES public.medical_encounters(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: refresh_tokens refresh_tokens_userId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.refresh_tokens
    ADD CONSTRAINT "refresh_tokens_userId_fkey" FOREIGN KEY ("userId") REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: review_criteria_scores review_criteria_scores_reviewId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.review_criteria_scores
    ADD CONSTRAINT "review_criteria_scores_reviewId_fkey" FOREIGN KEY ("reviewId") REFERENCES public.reviews(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: review_moderation_logs review_moderation_logs_reviewId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.review_moderation_logs
    ADD CONSTRAINT "review_moderation_logs_reviewId_fkey" FOREIGN KEY ("reviewId") REFERENCES public.reviews(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: review_reports review_reports_reviewId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.review_reports
    ADD CONSTRAINT "review_reports_reviewId_fkey" FOREIGN KEY ("reviewId") REFERENCES public.reviews(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: review_responses review_responses_responderId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.review_responses
    ADD CONSTRAINT "review_responses_responderId_fkey" FOREIGN KEY ("responderId") REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: review_responses review_responses_reviewId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.review_responses
    ADD CONSTRAINT "review_responses_reviewId_fkey" FOREIGN KEY ("reviewId") REFERENCES public.reviews(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: reviews reviews_appointmentId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.reviews
    ADD CONSTRAINT "reviews_appointmentId_fkey" FOREIGN KEY ("appointmentId") REFERENCES public.appointments(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: reviews reviews_doctorId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.reviews
    ADD CONSTRAINT "reviews_doctorId_fkey" FOREIGN KEY ("doctorId") REFERENCES public.doctors(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: reviews reviews_hospitalId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.reviews
    ADD CONSTRAINT "reviews_hospitalId_fkey" FOREIGN KEY ("hospitalId") REFERENCES public.hospitals(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: reviews reviews_userId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.reviews
    ADD CONSTRAINT "reviews_userId_fkey" FOREIGN KEY ("userId") REFERENCES public.users(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: schedule_exceptions schedule_exceptions_doctorWorkplaceId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.schedule_exceptions
    ADD CONSTRAINT "schedule_exceptions_doctorWorkplaceId_fkey" FOREIGN KEY ("doctorWorkplaceId") REFERENCES public.doctor_workplaces(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: screening_media screening_media_sessionId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.screening_media
    ADD CONSTRAINT "screening_media_sessionId_fkey" FOREIGN KEY ("sessionId") REFERENCES public.pre_exam_sessions(id) ON UPDATE CASCADE ON DELETE CASCADE;


--
-- Name: users users_hospitalId_fkey; Type: FK CONSTRAINT; Schema: public; Owner: postgres
--

ALTER TABLE ONLY public.users
    ADD CONSTRAINT "users_hospitalId_fkey" FOREIGN KEY ("hospitalId") REFERENCES public.hospitals(id) ON UPDATE CASCADE ON DELETE SET NULL;


--
-- Name: SCHEMA public; Type: ACL; Schema: -; Owner: postgres
--

REVOKE USAGE ON SCHEMA public FROM PUBLIC;


--
-- PostgreSQL database dump complete
--

\unrestrict I2ll64guCm7T6KYrwMGOq0sngJkf0GDXrH37OmhNtwJLvh8IuKRgnbIzIBcwyEJ

