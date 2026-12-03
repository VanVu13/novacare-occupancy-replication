import { createHash, randomUUID } from 'crypto';
import { mkdir, readFile, writeFile } from 'fs/promises';
import os from 'os';
import path from 'path';
import { performance } from 'perf_hooks';
import { BadRequestException, ConflictException, ForbiddenException, NotFoundException } from '@nestjs/common';
import { AppointmentStatus, Prisma, PrismaClient, SlotStatus } from '@prisma/client';
import { AppointmentsService } from '../src/modules/appointments/appointments.service';
import { SlotStatusService } from '../src/modules/schedules/slot-status.service';
import { contiguousSlotWindow } from '../src/modules/schedules/contiguous-slot-window';
import { PreExamService } from '../src/modules/pre-exam/pre-exam.service';
import {
  BookingChannel,
  UnifiedClaimHooks,
  UnifiedOccupancyClaimService,
} from '../src/modules/appointments/unified-occupancy-claim.service';

/**
 * Reproducible Paper Benchmark Harness (Integrated V1 + Ablations + Deadlock + Isolation Suite)
 *
 * Key rigor guarantees:
 *  - V1 invokes the REAL integrated `AppointmentsService.create` and
 *    `PreExamService.createAppointmentFromPreExam` (no simplified mock service).
 *  - Independent DB oracle reads committed `appointments` and `appointment_slot_bookings`
 *    directly from PostgreSQL rather than trusting client-side success counts.
 *  - Evaluates:
 *      E1 (V0 vs V1):           conv vs conv, C=1, N=2 (30 trials each)
 *      E2 (V0 vs V1):           conv vs AI, C=1, N=2 (V0=30; V1=4 modes x 30 = 120)
 *      E6a (V1):                2-slot atomic commit (30) + fault-injection rollback (30)
 *      E6b (V1 Lock Ordering):  overlapping 2-slot [s1,s2] vs [s2,s1] unsorted vs sorted (30 each)
 *      E_iso (V1):              READ COMMITTED vs REPEATABLE READ vs SERIALIZABLE (30 each)
 *      E_cap (V1):              C=5, N=20 mixed (30 trials)
 *      E_load (V1):             C=1 and C=5, N in {10, 25, 50, 100}
 *      E_ablation (GUO):        Guarded-UPDATE-only (no FOR UPDATE), C=5, N in {10, 25, 50}
 *      E_occ_fixed (OCC-3):     version CAS, 3 retries, no backoff, C=5, N in {10, 25, 50}
 *      E_occ_tuned (OCC-10B):   version CAS, 10 retries, exp backoff + jitter, C=5, N in {10, 25, 50}
 *  - Auto-computes exact totals, per-scenario 95% Clopper-Pearson CIs (never pooled across
 *    heterogeneous modes), and exact two-sided binomial p-value for shared-barrier fairness.
 */

const baseDbUrl = process.env.DATABASE_URL;
if (!baseDbUrl) {
  throw new Error('DATABASE_URL is required.');
}
const parsedUrl = new URL(baseDbUrl);
if (parsedUrl.hostname !== '127.0.0.1' && parsedUrl.hostname !== 'localhost') {
  throw new Error(`Refusing to run against non-local database host: ${parsedUrl.hostname}`);
}
if (!parsedUrl.searchParams.has('connection_limit')) {
  parsedUrl.searchParams.set('connection_limit', '50');
}
if (!parsedUrl.searchParams.has('pool_timeout')) {
  parsedUrl.searchParams.set('pool_timeout', '30');
}
const effectiveDbUrl = parsedUrl.toString();

const prisma = new PrismaClient({
  datasources: { db: { url: effectiveDbUrl } },
});

const slotStatusService = new SlotStatusService(prisma as any);
const unifiedClaimService = new UnifiedOccupancyClaimService(prisma as any, slotStatusService);
// Real integrated production services (V1)
const appointmentsServiceV1 = new AppointmentsService(prisma as any, slotStatusService, unifiedClaimService);
const preExamServiceV1 = new PreExamService(prisma as any, {} as any, unifiedClaimService);

/**
 * Exact pre-patch V0 AI pre-examination behavior (preserved solely for side-by-side baseline
 * reproduction on the same clean database): non-locking findUnique outside tx + unguarded increment.
 */
async function v0LegacyCreateFromPreExam(
  userId: string,
  sessionId: string,
  selectedSlotId: string,
  patientProfileId: string,
) {
  const session = await prisma.preExamSession.findFirst({
    where: { id: sessionId, userId, status: 'COMPLETED' },
  });
  if (!session) throw new NotFoundException('Session not found');
  const structured = session.structuredData as any;
  const slot = await prisma.appointmentSlot.findUnique({
    where: { id: selectedSlotId },
    include: { doctorWorkplace: { include: { doctor: true, hospital: true, specialty: true } } },
  });
  if (!slot || !slot.isAvailable || slot.bookedCount >= slot.capacity) {
    throw new BadRequestException('Khung giờ không còn trống');
  }
  const bookingCode = `BKV0-${randomUUID().replace(/-/g, '').slice(0, 10).toUpperCase()}`;
  const consultationFee = Number(slot.doctorWorkplace.consultationFee) || 0;
  const expiresAt = new Date(Date.now() + 30 * 60_000);
  return prisma.$transaction(async (tx) => {
    const apt = await tx.appointment.create({
      data: {
        bookingCode,
        patientProfileId,
        slotId: selectedSlotId,
        userId,
        reason: structured?.chiefComplaint || 'Khám theo phiếu tiền khám',
        symptoms: structured?.symptoms?.join(', ') || '',
        totalPrice: consultationFee,
        consultationFee,
        expiresAt,
        status: 'AWAITING_PAYMENT',
      },
    });
    await tx.appointmentStatusHistory.create({
      data: { appointmentId: apt.id, status: 'AWAITING_PAYMENT', note: 'V0 legacy pre-exam' },
    });
    await tx.appointmentSlot.update({
      where: { id: selectedSlotId },
      data: { bookedCount: { increment: 1 } },
    });
    return apt;
  });
}

/**
 * Exact pre-patch V0 conventional booking behavior (`AppointmentsService.create` at HEAD):
 * acquires `SELECT * FROM "appointment_slots" WHERE id = $1 FOR UPDATE` inside default-isolation
 * transaction, checks availability, inserts appointment + SlotBooking, and increments bookedCount.
 */
async function v0LegacyCreateConventional(
  userId: string,
  patientProfileId: string,
  slotId: string,
  idempotencyKey: string,
  afterLock?: () => Promise<void>,
) {
  const profile = await prisma.patientProfile.findFirst({
    where: { id: patientProfileId, userId, deletedAt: null },
  });
  if (!profile) throw new ForbiddenException('Profile not owned');
  const existing = await prisma.appointment.findUnique({ where: { idempotencyKey } });
  if (existing) return existing;

  return prisma.$transaction(async (tx) => {
    const primarySlots = await tx.$queryRawUnsafe<any[]>(
      `SELECT * FROM "appointment_slots" WHERE id = $1 FOR UPDATE`,
      slotId,
    );
    if (!primarySlots || primarySlots.length === 0) {
      throw new NotFoundException('Khung giờ khám không tồn tại');
    }
    const primarySlotData = primarySlots[0];
    const doctorWorkplaceId = primarySlotData.doctorWorkplaceId ?? primarySlotData.doctor_workplace_id;
    const primaryStartTime = new Date(primarySlotData.startTime ?? primarySlotData.start_time);
    const roomSession = await tx.clinicRoomSession.findUnique({
      where: { slotId },
      include: { room: true, service: true },
    });
    const workplace = await tx.doctorWorkplace.findUnique({
      where: { id: doctorWorkplaceId },
      include: { doctor: true, hospital: true, specialty: true },
    });
    if (!workplace) throw new NotFoundException('Workplace not found');

    const slotsFromStart = await tx.appointmentSlot.findMany({
      where: { doctorWorkplaceId, startTime: { gte: primaryStartTime } },
      orderBy: { startTime: 'asc' },
      take: 96,
    });
    let candidateSlots = contiguousSlotWindow(slotsFromStart, 30);
    if (!candidateSlots.length) {
      throw new ConflictException('Không đủ khung giờ trống liên tiếp cho dịch vụ này');
    }
    const requiredSlotIds = candidateSlots.map((s) => s.id);
    await tx.$queryRawUnsafe(
      `SELECT * FROM "appointment_slots" WHERE id = ANY($1::text[]) FOR UPDATE`,
      requiredSlotIds,
    );
    if (afterLock) {
      await afterLock();
    }
    candidateSlots = await tx.appointmentSlot.findMany({
      where: { id: { in: requiredSlotIds } },
      orderBy: { startTime: 'asc' },
    });
    for (const slotItem of candidateSlots) {
      if (slotItem.status !== SlotStatus.AVAILABLE || slotItem.bookedCount >= slotItem.capacity) {
        throw new ConflictException('Khung giờ này vừa được đặt bởi bệnh nhân khác.');
      }
    }
    const overallEndTime = new Date(candidateSlots[candidateSlots.length - 1].endTime);
    const overlapping = await tx.appointment.findFirst({
      where: {
        patientProfileId,
        status: { notIn: [AppointmentStatus.CANCELLED, AppointmentStatus.EXPIRED, AppointmentStatus.COMPLETED] },
        slot: { startTime: { lt: overallEndTime }, endTime: { gt: primaryStartTime } },
      },
    });
    if (overlapping) throw new ConflictException('Trùng lịch khám');

    const consultationFee = roomSession ? 0 : Number(workplace.consultationFee);
    const bookingCode = `NOVAV0-${randomUUID().replace(/-/g, '').slice(0, 8).toUpperCase()}`;
    const appointment = await tx.appointment.create({
      data: {
        bookingCode,
        patientProfileId,
        slotId,
        serviceBookingMode: 'DOCTOR',
        userId,
        status: AppointmentStatus.PENDING,
        totalPrice: consultationFee,
        consultationFee,
        serviceFee: 0,
        idempotencyKey,
        expiresAt: new Date(Date.now() + 15 * 60_000),
      },
    });
    for (const reqSlotId of requiredSlotIds) {
      await tx.appointmentSlotBooking.create({
        data: { appointmentId: appointment.id, slotId: reqSlotId },
      });
      const updatedSlot = await tx.appointmentSlot.update({
        where: { id: reqSlotId },
        data: { bookedCount: { increment: 1 }, version: { increment: 1 } },
      });
      const newStatus = await slotStatusService.resolveStatus(tx, updatedSlot);
      await tx.appointmentSlot.update({
        where: { id: reqSlotId },
        data: { status: newStatus, isAvailable: newStatus === SlotStatus.AVAILABLE },
      });
    }
    await tx.appointmentStatusHistory.create({
      data: { appointmentId: appointment.id, status: AppointmentStatus.PENDING, note: 'V0 conventional' },
    });
    return appointment;
  });
}

type AttemptResult = {
  name: string;
  channel: BookingChannel;
  ok: boolean;
  elapsedMs: number;
  retries: number;
  appointmentId?: string;
  error?: {
    name: string;
    code: string | null;
    httpStatus: number | null;
    isSerializationError: boolean;
    isDeadlockError: boolean;
    message: string;
  };
};

type TrialRecord = {
  scenario: string;
  version: 'V0' | 'V1' | 'GUO' | 'OCC_FIXED' | 'OCC_TUNED';
  mode: string;
  isolationLevel: string;
  capacity: number;
  concurrency: number;
  trial: number;
  wallClockMs: number;
  calls: number;
  succeeded: number;
  dbCommittedAppointments: number;
  conflicts: number;
  serializationErrors: number;
  deadlockErrors: number;
  otherErrors: number;
  totalRetries: number;
  normalWins: number;
  aiWins: number;
  overCapacity: boolean;
  underUtilized: boolean;
  negativeBookedCount: boolean;
  counterMismatch: boolean;
  membershipMismatch: boolean;
  slotStateInconsistent: boolean;
  residualRowsAfterCleanup: number;
  latenciesAllMs: number[];
  latenciesSuccessMs: number[];
  latenciesConflictMs: number[];
};

const allTrials: TrialRecord[] = [];

function mean(values: number[]): number {
  if (!values.length) return 0;
  return values.reduce((a, b) => a + b, 0) / values.length;
}

function percentile(values: number[], p: number): number {
  if (!values.length) return 0;
  const sorted = [...values].sort((a, b) => a - b);
  return sorted[Math.max(0, Math.ceil(p * sorted.length) - 1)];
}

function clopperPearson95(k: number, n: number): [number, number] {
  if (n <= 0) return [0, 1];
  const alpha = 0.05;
  if (k === 0) return [0, 1 - Math.pow(alpha / 2, 1 / n)];
  if (k === n) return [Math.pow(alpha / 2, 1 / n), 1];

  const logGamma = (z: number): number => {
    const g = 7;
    const p = [
      0.99999999999980993, 676.5203681218851, -1259.1392167224028,
      771.32342877765313, -176.61502916214059, 12.507343278686905,
      -0.13857109526572012, 9.9843695780195716e-6, 1.5056327351493116e-7,
    ];
    if (z < 0.5) return Math.log(Math.PI / Math.sin(Math.PI * z)) - logGamma(1 - z);
    z -= 1;
    let x = p[0];
    for (let i = 1; i < g + 2; i++) x += p[i] / (z + i);
    const t = z + g + 0.5;
    return 0.5 * Math.log(2 * Math.PI) + (z + 0.5) * Math.log(t) - t + Math.log(x);
  };
  const betacf = (a: number, b: number, x: number): number => {
    let c = 1;
    let d = 1 - ((a + b) * x) / (a + 1);
    if (Math.abs(d) < 1e-30) d = 1e-30;
    d = 1 / d;
    let h = d;
    for (let m = 1; m <= 200; m++) {
      const m2 = 2 * m;
      let aa = (m * (b - m) * x) / ((a - 1 + m2) * (a + m2));
      d = 1 + aa * d;
      if (Math.abs(d) < 1e-30) d = 1e-30;
      c = 1 + aa / c;
      if (Math.abs(c) < 1e-30) c = 1e-30;
      d = 1 / d;
      h *= d * c;
      aa = (-(a + m) * (a + b + m) * x) / ((a + m2) * (a + 1 + m2));
      d = 1 + aa * d;
      if (Math.abs(d) < 1e-30) d = 1e-30;
      c = 1 + aa / c;
      if (Math.abs(c) < 1e-30) c = 1e-30;
      d = 1 / d;
      const del = d * c;
      h *= del;
      if (Math.abs(del - 1) < 3e-12) break;
    }
    return h;
  };
  const betainc = (x: number, a: number, b: number): number => {
    if (x <= 0) return 0;
    if (x >= 1) return 1;
    const bt = Math.exp(logGamma(a + b) - logGamma(a) - logGamma(b) + a * Math.log(x) + b * Math.log(1 - x));
    if (x < (a + 1) / (a + b + 2)) return (bt * betacf(a, b, x)) / a;
    return 1 - (bt * betacf(b, a, 1 - x)) / b;
  };
  const betaQuantile = (target: number, a: number, b: number): number => {
    let lo = 0;
    let hi = 1;
    for (let i = 0; i < 80; i++) {
      const mid = (lo + hi) / 2;
      if (betainc(mid, a, b) < target) lo = mid;
      else hi = mid;
    }
    return (lo + hi) / 2;
  };
  return [betaQuantile(alpha / 2, k, n - k + 1), betaQuantile(1 - alpha / 2, k + 1, n - k)];
}

/** Exact two-sided binomial p-value for H0: p = 0.5 */
function binomialTwoSidedP(k: number, n: number): number {
  const minK = Math.min(k, n - k);
  const logFact = (m: number) => {
    let s = 0;
    for (let i = 2; i <= m; i++) s += Math.log(i);
    return s;
  };
  const logN = logFact(n);
  let tail = 0;
  for (let i = 0; i <= minK; i++) {
    tail += Math.exp(logN - logFact(i) - logFact(n - i) - n * Math.log(2));
  }
  return Math.min(1, 2 * tail);
}

function isPgDeadlockError(err: any): boolean {
  const code = String(err?.code || err?.meta?.code || '');
  const msg = String(err?.message || '').toLowerCase();
  return code === '40P01' || msg.includes('deadlock detected');
}

function isPgSerializationError(err: any): boolean {
  if (isPgDeadlockError(err)) return false;
  const code = String(err?.code || err?.meta?.code || '');
  const msg = String(err?.message || '').toLowerCase();
  return (
    code === '40001' ||
    code === 'P2034' ||
    msg.includes('could not serialize access') ||
    msg.includes('write conflict')
  );
}

function createBarrier(parties: number) {
  let arrived = 0;
  let release!: () => void;
  const gate = new Promise<void>((resolve) => {
    release = resolve;
  });
  return async () => {
    arrived++;
    if (arrived >= parties) release();
    else await gate;
  };
}

function createSignal() {
  let resolveFn!: () => void;
  const promise = new Promise<void>((resolve) => {
    resolveFn = resolve;
  });
  return { wait: () => promise, fire: () => resolveFn() };
}

async function runAttempt(
  name: string,
  channel: BookingChannel,
  fn: () => Promise<{ appointmentId?: string; retries?: number }>,
): Promise<AttemptResult> {
  const start = performance.now();
  try {
    const res = await fn();
    return {
      name,
      channel,
      ok: true,
      elapsedMs: performance.now() - start,
      retries: res.retries ?? 0,
      appointmentId: res.appointmentId,
    };
  } catch (err: any) {
    const elapsedMs = performance.now() - start;
    const code = err?.code || err?.meta?.code || null;
    const httpStatus = typeof err?.getStatus === 'function' ? err.getStatus() : null;
    const deadlock = isPgDeadlockError(err);
    const serialization = isPgSerializationError(err);
    return {
      name,
      channel,
      ok: false,
      elapsedMs,
      retries: err?.occRetries ?? 0,
      error: {
        name: err?.name || 'Error',
        code: code ? String(code) : null,
        httpStatus,
        isSerializationError: serialization,
        isDeadlockError: deadlock,
        message: String(err?.message || 'Unknown error').slice(0, 260),
      },
    };
  }
}

let slotCounter = 0;

async function createSyntheticPatients(count: number) {
  const users: Array<{ userId: string; profileId: string }> = [];
  for (let i = 0; i < count; i++) {
    const id = randomUUID();
    const user = await prisma.user.create({
      data: { passwordHash: 'synthetic-paper-only', fullName: `Paper Synthetic ${id.slice(0, 8)}` },
      select: { id: true, fullName: true },
    });
    const profile = await prisma.patientProfile.create({
      data: { userId: user.id, fullName: user.fullName, isDefault: true },
      select: { id: true },
    });
    users.push({ userId: user.id, profileId: profile.id });
  }
  return users;
}

async function createCompletedPreExamSession(userId: string) {
  return prisma.preExamSession.create({
    data: {
      userId,
      status: 'COMPLETED',
      expiresAt: new Date(Date.now() + 60 * 60_000),
      structuredData: { chiefComplaint: 'Synthetic pre-exam headache', symptoms: ['headache'] },
    },
    select: { id: true },
  });
}

async function createSyntheticSlot(workplaceId: string, capacity: number, partOffset = 0, baseIndex?: number) {
  const idx = baseIndex ?? ++slotCounter;
  const startTime = new Date(Date.now() + 15 * 24 * 60 * 60_000 + idx * 2 * 60 * 60_000 + partOffset * 30 * 60_000);
  startTime.setSeconds(0, 0);
  const endTime = new Date(startTime.getTime() + 30 * 60_000);
  const date = new Date(Date.UTC(startTime.getUTCFullYear(), startTime.getUTCMonth(), startTime.getUTCDate()));
  return prisma.appointmentSlot.create({
    data: {
      doctorWorkplaceId: workplaceId,
      date,
      startTime,
      endTime,
      capacity,
      bookedCount: 0,
      isAvailable: true,
      isActive: true,
      status: SlotStatus.AVAILABLE,
    },
  });
}

async function cleanupTrial(slotIds: string[], userIds: string[]): Promise<number> {
  if (slotIds.length) {
    const appts = await prisma.appointment.findMany({
      where: { slotId: { in: slotIds } },
      select: { id: true },
    });
    const apptIds = appts.map((a) => a.id);
    if (apptIds.length) {
      await prisma.appointmentSlotBooking.deleteMany({ where: { appointmentId: { in: apptIds } } });
      await prisma.appointmentStatusHistory.deleteMany({ where: { appointmentId: { in: apptIds } } });
    }
    await prisma.appointmentSlotBooking.deleteMany({ where: { slotId: { in: slotIds } } });
    if (userIds.length) {
      await prisma.preExamSession.deleteMany({ where: { userId: { in: userIds } } });
    }
    if (apptIds.length) {
      await prisma.appointment.deleteMany({ where: { id: { in: apptIds } } });
    }
    await prisma.appointmentSlot.deleteMany({ where: { id: { in: slotIds } } });
  }
  if (userIds.length) {
    await prisma.preExamSession.deleteMany({ where: { userId: { in: userIds } } });
    await prisma.patientProfile.deleteMany({ where: { userId: { in: userIds } } });
    await prisma.user.deleteMany({ where: { id: { in: userIds } } });
  }
  const remainingSlots = slotIds.length
    ? await prisma.appointmentSlot.count({ where: { id: { in: slotIds } } })
    : 0;
  const remainingUsers = userIds.length
    ? await prisma.user.count({ where: { id: { in: userIds } } })
    : 0;
  return remainingSlots + remainingUsers;
}

/**
 * Independent DB-based oracle: inspects `appointment_slots`, `appointments`,
 * and `appointment_slot_bookings` directly from PostgreSQL.
 */
async function inspectAndRecord(params: {
  scenario: string;
  version: 'V0' | 'V1' | 'GUO' | 'OCC_FIXED' | 'OCC_TUNED';
  mode: string;
  isolationLevel: string;
  capacity: number;
  concurrency: number;
  trial: number;
  wallClockMs: number;
  attempts: AttemptResult[];
  slotIds: string[];
  userIds: string[];
  expectedSuccessCap: number;
  expectZeroWrites?: boolean;
  isMultiSlotSingleBooking?: boolean;
}) {
  const {
    scenario,
    version,
    mode,
    isolationLevel,
    capacity,
    concurrency,
    trial,
    wallClockMs,
    attempts,
    slotIds,
    userIds,
    expectedSuccessCap,
    expectZeroWrites = false,
    isMultiSlotSingleBooking = false,
  } = params;

  const slots = await prisma.appointmentSlot.findMany({
    where: { id: { in: slotIds } },
    orderBy: { startTime: 'asc' },
    select: { id: true, capacity: true, bookedCount: true, status: true, isAvailable: true },
  });

  // Independent DB read of committed appointments targeting these slots
  const dbCommittedAppointments = await prisma.appointment.count({
    where: { slotId: { in: slotIds } },
  });

  // Independent DB read of membership rows per slot
  const memberships = await prisma.appointmentSlotBooking.groupBy({
    by: ['slotId'],
    where: { slotId: { in: slotIds } },
    _count: { _all: true },
  });
  const memMap = new Map(memberships.map((m) => [m.slotId, m._count._all]));

  const succeeded = attempts.filter((a) => a.ok).length;
  const deadlockErrors = attempts.filter((a) => !a.ok && a.error?.isDeadlockError).length;
  const serializationErrors = attempts.filter((a) => !a.ok && a.error?.isSerializationError).length;
  const conflicts = attempts.filter(
    (a) =>
      !a.ok &&
      !a.error?.isDeadlockError &&
      !a.error?.isSerializationError &&
      (a.error?.httpStatus === 409 || a.error?.httpStatus === 400),
  ).length;
  const otherErrors = attempts.length - succeeded - deadlockErrors - serializationErrors - conflicts;
  const totalRetries = attempts.reduce((sum, a) => sum + a.retries, 0);

  const normalWins = attempts.filter((a) => a.ok && a.channel === 'CONVENTIONAL').length;
  const aiWins = attempts.filter((a) => a.ok && a.channel === 'AI_PRE_EXAM').length;

  // Independent occupancy O_s from DB committed appointments
  const expectedPerSlot = expectZeroWrites ? 0 : dbCommittedAppointments;

  const overCapacity =
    slots.some((s) => s.bookedCount > s.capacity) ||
    (!expectZeroWrites && dbCommittedAppointments > expectedSuccessCap) ||
    (!expectZeroWrites && succeeded > expectedSuccessCap);
  const underUtilized =
    !expectZeroWrites &&
    !isMultiSlotSingleBooking &&
    dbCommittedAppointments < expectedSuccessCap;
  const negativeBookedCount = slots.some((s) => s.bookedCount < 0);
  const counterMismatch =
    dbCommittedAppointments !== (expectZeroWrites ? 0 : succeeded) ||
    slots.some((s) => s.bookedCount !== expectedPerSlot);
  const membershipMismatch = slots.some((s) => (memMap.get(s.id) ?? 0) !== expectedPerSlot);
  const slotStateInconsistent = slots.some((s) => {
    const shouldBeAvailable = s.bookedCount < s.capacity;
    return (
      s.isAvailable !== shouldBeAvailable ||
      s.status !== (shouldBeAvailable ? SlotStatus.AVAILABLE : SlotStatus.FULL)
    );
  });

  const residualRowsAfterCleanup = await cleanupTrial(slotIds, userIds);

  allTrials.push({
    scenario,
    version,
    mode,
    isolationLevel,
    capacity,
    concurrency,
    trial,
    wallClockMs,
    calls: attempts.length,
    succeeded,
    dbCommittedAppointments,
    conflicts,
    serializationErrors,
    deadlockErrors,
    otherErrors,
    totalRetries,
    normalWins,
    aiWins,
    overCapacity,
    underUtilized,
    negativeBookedCount,
    counterMismatch,
    membershipMismatch,
    slotStateInconsistent,
    residualRowsAfterCleanup,
    latenciesAllMs: attempts.map((a) => a.elapsedMs),
    latenciesSuccessMs: attempts.filter((a) => a.ok).map((a) => a.elapsedMs),
    latenciesConflictMs: attempts.filter((a) => !a.ok).map((a) => a.elapsedMs),
  });
}

function summarizeScenarios(trials: TrialRecord[]) {
  const groups = new Map<string, TrialRecord[]>();
  for (const t of trials) {
    const key = `${t.scenario}|${t.version}|${t.mode}|${t.isolationLevel}|C${t.capacity}|N${t.concurrency}`;
    const arr = groups.get(key) ?? [];
    arr.push(t);
    groups.set(key, arr);
  }

  const summaries: Array<Record<string, unknown>> = [];
  for (const [, list] of groups) {
    const first = list[0];
    const nTrials = list.length;
    const totalCalls = list.reduce((s, r) => s + r.calls, 0);
    const totalSucceeded = list.reduce((s, r) => s + r.succeeded, 0);
    const totalDbCommitted = list.reduce((s, r) => s + r.dbCommittedAppointments, 0);
    const totalConflicts = list.reduce((s, r) => s + r.conflicts, 0);
    const totalSerializationErrors = list.reduce((s, r) => s + r.serializationErrors, 0);
    const totalDeadlockErrors = list.reduce((s, r) => s + r.deadlockErrors, 0);
    const totalOtherErrors = list.reduce((s, r) => s + r.otherErrors, 0);
    const totalRetries = list.reduce((s, r) => s + r.totalRetries, 0);
    const normalWins = list.reduce((s, r) => s + r.normalWins, 0);
    const aiWins = list.reduce((s, r) => s + r.aiWins, 0);
    const overCapacityTrials = list.filter((r) => r.overCapacity).length;
    const underUtilizedTrials = list.filter((r) => r.underUtilized).length;
    const negativeTrials = list.filter((r) => r.negativeBookedCount).length;
    const counterMismatchTrials = list.filter((r) => r.counterMismatch).length;
    const membershipMismatchTrials = list.filter((r) => r.membershipMismatch).length;
    const slotStateInconsistentTrials = list.filter((r) => r.slotStateInconsistent).length;
    const totalResidualRows = list.reduce((s, r) => s + r.residualRowsAfterCleanup, 0);

    const allLat = list.flatMap((r) => r.latenciesAllMs);
    const sucLat = list.flatMap((r) => r.latenciesSuccessMs);
    const conLat = list.flatMap((r) => r.latenciesConflictMs);
    const totalWallSec = list.reduce((s, r) => s + r.wallClockMs, 0) / 1000;
    const burstCompletionRate = totalWallSec > 0 ? totalCalls / totalWallSec : 0;
    const [overCiLo, overCiHi] = clopperPearson95(overCapacityTrials, nTrials);

    summaries.push({
      scenario: first.scenario,
      version: first.version,
      mode: first.mode,
      isolationLevel: first.isolationLevel,
      capacity: first.capacity,
      concurrency: first.concurrency,
      trials: nTrials,
      totalCalls,
      totalSucceeded,
      totalDbCommitted,
      totalConflicts,
      totalSerializationErrors,
      totalDeadlockErrors,
      totalOtherErrors,
      totalRetries,
      normalWins,
      aiWins,
      binomialFairnessP:
        first.mode === 'shared_barrier' && normalWins + aiWins > 0
          ? Number(binomialTwoSidedP(normalWins, normalWins + aiWins).toFixed(4))
          : null,
      overCapacityTrials,
      overCapacityRate: Number((overCapacityTrials / nTrials).toFixed(4)),
      overCapacityCi95: [Number(overCiLo.toFixed(4)), Number(overCiHi.toFixed(4))],
      underUtilizedTrials,
      negativeTrials,
      counterMismatchTrials,
      membershipMismatchTrials,
      slotStateInconsistentTrials,
      totalResidualRows,
      burstCompletionReqPerSec: Number(burstCompletionRate.toFixed(2)),
      avgWallClockMs: Number(mean(list.map((r) => r.wallClockMs)).toFixed(2)),
      latencyAllMs: {
        mean: Number(mean(allLat).toFixed(2)),
        p50: Number(percentile(allLat, 0.5).toFixed(2)),
        p95: Number(percentile(allLat, 0.95).toFixed(2)),
      },
      latencySuccessMs: {
        mean: Number(mean(sucLat).toFixed(2)),
        p50: Number(percentile(sucLat, 0.5).toFixed(2)),
        p95: Number(percentile(sucLat, 0.95).toFixed(2)),
      },
      latencyConflictMs: {
        mean: Number(mean(conLat).toFixed(2)),
        p50: Number(percentile(conLat, 0.5).toFixed(2)),
        p95: Number(percentile(conLat, 0.95).toFixed(2)),
      },
    });
  }
  return summaries;
}

async function main() {
  const [dbMeta] = await prisma.$queryRaw<
    Array<{
      database: string;
      version: string;
      tx_isolation: string;
      default_tx_isolation: string;
      max_connections: string;
      lock_timeout: string;
      deadlock_timeout: string;
    }>
  >`
    SELECT
      current_database() AS database,
      version() AS version,
      current_setting('transaction_isolation') AS tx_isolation,
      current_setting('default_transaction_isolation') AS default_tx_isolation,
      current_setting('max_connections') AS max_connections,
      current_setting('lock_timeout') AS lock_timeout,
      current_setting('deadlock_timeout') AS deadlock_timeout
  `;

  const txIsoRC = await prisma.$transaction(async (tx) => {
    const r = await tx.$queryRaw<Array<{ iso: string }>>`SELECT current_setting('transaction_isolation') AS iso`;
    return r[0].iso;
  });
  const txIsoRR = await prisma.$transaction(
    async (tx) => {
      const r = await tx.$queryRaw<Array<{ iso: string }>>`SELECT current_setting('transaction_isolation') AS iso`;
      return r[0].iso;
    },
    { isolationLevel: Prisma.TransactionIsolationLevel.RepeatableRead },
  );
  const txIsoSer = await prisma.$transaction(
    async (tx) => {
      const r = await tx.$queryRaw<Array<{ iso: string }>>`SELECT current_setting('transaction_isolation') AS iso`;
      return r[0].iso;
    },
    { isolationLevel: Prisma.TransactionIsolationLevel.Serializable },
  );

  console.log('[ENV]', JSON.stringify({ ...dbMeta, txIsoRC, txIsoRR, txIsoSer, connectionLimit: parsedUrl.searchParams.get('connection_limit') }));

  await prisma.$executeRawUnsafe(`
    TRUNCATE TABLE
      "appointment_slot_bookings",
      "appointment_status_histories",
      "pre_exam_sessions",
      "appointments",
      "appointment_slots",
      "patient_profiles",
      "users",
      "medical_services",
      "doctor_workplaces",
      "doctors",
      "specialties",
      "hospitals"
    CASCADE
  `);

  const hospital = await prisma.hospital.create({ data: { name: `Paper Synthetic Hospital ${randomUUID().slice(0, 8)}` } });
  const specialty = await prisma.specialty.create({ data: { name: `Paper Synthetic Specialty ${randomUUID().slice(0, 8)}` } });
  const doctor = await prisma.doctor.create({
    data: { fullName: `Paper Synthetic Doctor ${randomUUID().slice(0, 8)}`, qualification: 'MD' },
  });
  const workplace = await prisma.doctorWorkplace.create({
    data: { doctorId: doctor.id, hospitalId: hospital.id, specialtyId: specialty.id, consultationFee: 150000 },
  });
  const longService60 = await prisma.medicalService.create({
    data: {
      hospitalId: hospital.id,
      specialtyId: specialty.id,
      name: `Paper Synthetic 60-Min Service ${randomUUID().slice(0, 8)}`,
      duration: 60,
      price: 200000,
    },
  });

  // Warm-up (excluded from measured set)
  {
    const slot = await createSyntheticSlot(workplace.id, 1);
    const [p] = await createSyntheticPatients(1);
    await appointmentsServiceV1.create(p.userId, {
      patientProfileId: p.profileId,
      slotId: slot.id,
      idempotencyKey: randomUUID(),
    } as any);
    await cleanupTrial([slot.id], [p.userId]);
  }

  // --------------------------------------------------------------------------
  // E1: Conventional vs Conventional (Real integrated AppointmentsService, 30 trials)
  // --------------------------------------------------------------------------
  // --------------------------------------------------------------------------
  // E1: Conventional vs Conventional (V0 = 30 trials; Integrated V1 = 30 trials)
  // --------------------------------------------------------------------------
  console.log('Running E1 V0 (pre-patch conv vs conv, 30 trials)...');
  for (let trial = 1; trial <= 30; trial++) {
    const slot = await createSyntheticSlot(workplace.id, 1);
    const pts = await createSyntheticPatients(2);
    const t0 = performance.now();
    const attempts = await Promise.all(
      pts.map((p, idx) =>
        runAttempt(`v0-conv-${idx + 1}`, 'CONVENTIONAL', async () => {
          const apt = await v0LegacyCreateConventional(p.userId, p.profileId, slot.id, randomUUID());
          return { appointmentId: apt.id };
        }),
      ),
    );
    await inspectAndRecord({
      scenario: 'E1_conv_vs_conv',
      version: 'V0',
      mode: 'concurrent_start',
      isolationLevel: txIsoRC,
      capacity: 1,
      concurrency: 2,
      trial,
      wallClockMs: performance.now() - t0,
      attempts,
      slotIds: [slot.id],
      userIds: pts.map((p) => p.userId),
      expectedSuccessCap: 1,
    });
  }

  console.log('Running E1 V1 (Integrated V1 conv vs conv, 30 trials)...');
  for (let trial = 1; trial <= 30; trial++) {
    const slot = await createSyntheticSlot(workplace.id, 1);
    const pts = await createSyntheticPatients(2);
    const t0 = performance.now();
    const attempts = await Promise.all(
      pts.map((p, idx) =>
        runAttempt(`v1-conv-${idx + 1}`, 'CONVENTIONAL', async () => {
          const apt = await appointmentsServiceV1.create(p.userId, {
            patientProfileId: p.profileId,
            slotId: slot.id,
            idempotencyKey: randomUUID(),
          } as any);
          return { appointmentId: apt.id };
        }),
      ),
    );
    await inspectAndRecord({
      scenario: 'E1_conv_vs_conv',
      version: 'V1',
      mode: 'concurrent_start',
      isolationLevel: txIsoRC,
      capacity: 1,
      concurrency: 2,
      trial,
      wallClockMs: performance.now() - t0,
      attempts,
      slotIds: [slot.id],
      userIds: pts.map((p) => p.userId),
      expectedSuccessCap: 1,
    });
  }

  // --------------------------------------------------------------------------
  // E2: Conventional vs AI Pre-Exam (V0 = 30; Integrated V1 = 5 modes x 30 = 150)
  // --------------------------------------------------------------------------
  console.log('Running E2 V0 (30 trials — pre-patch conv with 5 ms post-lock hold vs unguarded V0 AI)...');
  for (let trial = 1; trial <= 30; trial++) {
    const slot = await createSyntheticSlot(workplace.id, 1);
    const [pNorm, pAi] = await createSyntheticPatients(2);
    const preExam = await createCompletedPreExamSession(pAi.userId);
    const lockHeld = createSignal();
    const t0 = performance.now();
    const attempts = await Promise.all([
      runAttempt('v0-normal', 'CONVENTIONAL', async () => {
        const apt = await v0LegacyCreateConventional(
          pNorm.userId,
          pNorm.profileId,
          slot.id,
          randomUUID(),
          async () => {
            lockHeld.fire();
            await new Promise((r) => setTimeout(r, 5));
          },
        );
        return { appointmentId: apt.id };
      }),
      runAttempt('v0-ai-legacy', 'AI_PRE_EXAM', async () => {
        await lockHeld.wait();
        const apt = await v0LegacyCreateFromPreExam(pAi.userId, preExam.id, slot.id, pAi.profileId);
        return { appointmentId: apt.id };
      }),
    ]);
    await inspectAndRecord({
      scenario: 'E2_conv_vs_ai',
      version: 'V0',
      mode: 'matched_5ms_hold',
      isolationLevel: txIsoRC,
      capacity: 1,
      concurrency: 2,
      trial,
      wallClockMs: performance.now() - t0,
      attempts,
      slotIds: [slot.id],
      userIds: [pNorm.userId, pAi.userId],
      expectedSuccessCap: 1,
    });
  }

  console.log('Running E2 Integrated V1 (5 modes x 30 = 150 trials, incl. matched_5ms_hold)...');
  const e2Modes = ['matched_5ms_hold', 'concurrent_start', 'normal_first', 'ai_first', 'shared_barrier'] as const;
  for (const mode of e2Modes) {
    for (let trial = 1; trial <= 30; trial++) {
      const slot = await createSyntheticSlot(workplace.id, 1);
      const [pNorm, pAi] = await createSyntheticPatients(2);
      const preExam = await createCompletedPreExamSession(pAi.userId);

      let normHooks: UnifiedClaimHooks | undefined;
      let aiHooks: UnifiedClaimHooks | undefined;

      if (mode === 'matched_5ms_hold') {
        const lockHeld = createSignal();
        normHooks = {
          afterLock: async () => {
            lockHeld.fire();
            await new Promise((r) => setTimeout(r, 5));
          },
        };
        aiHooks = { beforeLock: async () => lockHeld.wait() };
      } else if (mode === 'normal_first') {
        const lockAcquired = createSignal();
        normHooks = {
          afterLock: async () => {
            lockAcquired.fire();
            await new Promise((r) => setTimeout(r, 3));
          },
        };
        aiHooks = { beforeLock: async () => lockAcquired.wait() };
      } else if (mode === 'ai_first') {
        const lockAcquired = createSignal();
        aiHooks = {
          afterLock: async () => {
            lockAcquired.fire();
            await new Promise((r) => setTimeout(r, 3));
          },
        };
        normHooks = { beforeLock: async () => lockAcquired.wait() };
      } else if (mode === 'shared_barrier') {
        const barrier = createBarrier(2);
        normHooks = { beforeLock: barrier };
        aiHooks = { beforeLock: barrier };
      }

      const t0 = performance.now();
      const attempts = await Promise.all([
        runAttempt('v1-normal', 'CONVENTIONAL', async () => {
          const apt = await appointmentsServiceV1.create(
            pNorm.userId,
            { patientProfileId: pNorm.profileId, slotId: slot.id, idempotencyKey: randomUUID() } as any,
            undefined,
            normHooks,
          );
          return { appointmentId: apt.id };
        }),
        runAttempt('v1-ai', 'AI_PRE_EXAM', async () => {
          const apt = await preExamServiceV1.createAppointmentFromPreExam(
            pAi.userId,
            preExam.id,
            slot.id,
            pAi.profileId,
            aiHooks,
          );
          return { appointmentId: apt.id };
        }),
      ]);

      await inspectAndRecord({
        scenario: 'E2_conv_vs_ai',
        version: 'V1',
        mode,
        isolationLevel: txIsoRC,
        capacity: 1,
        concurrency: 2,
        trial,
        wallClockMs: performance.now() - t0,
        attempts,
        slotIds: [slot.id],
        userIds: [pNorm.userId, pAi.userId],
        expectedSuccessCap: 1,
      });
    }
  }

  // --------------------------------------------------------------------------
  // E6a: Multi-slot Atomic Commit (30) & Fault-Injection Rollback (30)
  // --------------------------------------------------------------------------
  console.log('Running E6a Multi-slot Commit & Fault Rollback (30 each)...');
  for (let trial = 1; trial <= 30; trial++) {
    {
      const baseIdx = ++slotCounter;
      const s1 = await createSyntheticSlot(workplace.id, 1, 0, baseIdx);
      const s2 = await createSyntheticSlot(workplace.id, 1, 1, baseIdx);
      const [p] = await createSyntheticPatients(1);
      const t0 = performance.now();
      const res = await runAttempt('v1-multislot-ok', 'CONVENTIONAL', async () => {
        const apt = await appointmentsServiceV1.create(p.userId, {
          patientProfileId: p.profileId,
          slotId: s1.id,
          medicalServiceId: longService60.id,
          idempotencyKey: randomUUID(),
        } as any);
        return { appointmentId: apt.id };
      });
      await inspectAndRecord({
        scenario: 'E6a_multislot_commit',
        version: 'V1',
        mode: 'two_slot_atomic',
        isolationLevel: txIsoRC,
        capacity: 1,
        concurrency: 1,
        trial,
        wallClockMs: performance.now() - t0,
        attempts: [res],
        slotIds: [s1.id, s2.id],
        userIds: [p.userId],
        expectedSuccessCap: 1,
        isMultiSlotSingleBooking: true,
      });
    }

    {
      const baseIdx = ++slotCounter;
      const s1 = await createSyntheticSlot(workplace.id, 1, 0, baseIdx);
      const s2 = await createSyntheticSlot(workplace.id, 1, 1, baseIdx);
      const [p] = await createSyntheticPatients(1);
      const t0 = performance.now();
      const res = await runAttempt('v1-multislot-fault', 'CONVENTIONAL', async () => {
        const apt = await appointmentsServiceV1.create(
          p.userId,
          {
            patientProfileId: p.profileId,
            slotId: s1.id,
            medicalServiceId: longService60.id,
            idempotencyKey: randomUUID(),
          } as any,
          undefined,
          { injectFaultAfterFirstClaim: true },
        );
        return { appointmentId: apt.id };
      });
      await inspectAndRecord({
        scenario: 'E6a_multislot_fault_rollback',
        version: 'V1',
        mode: 'fault_after_first_claim',
        isolationLevel: txIsoRC,
        capacity: 1,
        concurrency: 1,
        trial,
        wallClockMs: performance.now() - t0,
        attempts: [res],
        slotIds: [s1.id, s2.id],
        userIds: [p.userId],
        expectedSuccessCap: 0,
        expectZeroWrites: true,
        isMultiSlotSingleBooking: true,
      });
    }
  }

  // --------------------------------------------------------------------------
  // E6b: Multi-slot Deadlock Test — Unsorted [s1,s2] vs [s2,s1] vs Sorted V1 (30 trials each)
  // --------------------------------------------------------------------------
  console.log('Running E6b Overlapping Multi-slot Deadlock Test (Unsorted vs Sorted, 30 each)...');
  for (const mode of ['unsorted_reverse_order', 'sorted_ascending_order'] as const) {
    const disableSort = mode === 'unsorted_reverse_order';
    for (let trial = 1; trial <= 30; trial++) {
      const baseIdx = ++slotCounter;
      const s1 = await createSyntheticSlot(workplace.id, 2, 0, baseIdx);
      const s2 = await createSyntheticSlot(workplace.id, 2, 1, baseIdx);
      const [p1, p2] = await createSyntheticPatients(2);
      // Barrier between lock 1 and lock 2 in unsorted mode deterministically exposes cyclic wait;
      // in sorted mode, Tx2 blocks at lock 1 (same first slot) so barrier is not used (or timeout-free).
      const betweenBarrier = disableSort ? createBarrier(2) : undefined;
      const startBarrier = !disableSort ? createBarrier(2) : undefined;

      const t0 = performance.now();
      const attempts = await Promise.all([
        runAttempt('ms-tx-A', 'CONVENTIONAL', async () => {
          return prisma.$transaction(async (tx) => {
            const updated = await unifiedClaimService.lockAndClaimSlots(tx, [s1.id, s2.id], {
              lockOrderOverride: disableSort ? [s1.id, s2.id] : undefined,
              beforeLock: startBarrier,
              betweenLocks: betweenBarrier,
            });
            const apt = await tx.appointment.create({
              data: {
                bookingCode: `MS-${randomUUID().replace(/-/g, '').slice(0, 10)}`,
                patientProfileId: p1.profileId,
                slotId: s1.id,
                userId: p1.userId,
                status: 'PENDING',
                totalPrice: 150000,
                consultationFee: 150000,
                serviceFee: 0,
                idempotencyKey: randomUUID(),
              },
            });
            await unifiedClaimService.recordMembershipsAndResolveStatus(tx, apt.id, [s1.id, s2.id], updated);
            return { appointmentId: apt.id };
          });
        }),
        runAttempt('ms-tx-B', 'CONVENTIONAL', async () => {
          return prisma.$transaction(async (tx) => {
            const updated = await unifiedClaimService.lockAndClaimSlots(tx, [s1.id, s2.id], {
              lockOrderOverride: disableSort ? [s2.id, s1.id] : undefined,
              beforeLock: startBarrier,
              betweenLocks: betweenBarrier,
            });
            const apt = await tx.appointment.create({
              data: {
                bookingCode: `MS-${randomUUID().replace(/-/g, '').slice(0, 10)}`,
                patientProfileId: p2.profileId,
                slotId: s1.id,
                userId: p2.userId,
                status: 'PENDING',
                totalPrice: 150000,
                consultationFee: 150000,
                serviceFee: 0,
                idempotencyKey: randomUUID(),
              },
            });
            await unifiedClaimService.recordMembershipsAndResolveStatus(tx, apt.id, [s1.id, s2.id], updated);
            return { appointmentId: apt.id };
          });
        }),
      ]);

      await inspectAndRecord({
        scenario: 'E6b_multislot_deadlock',
        version: 'V1',
        mode,
        isolationLevel: txIsoRC,
        capacity: 2,
        concurrency: 2,
        trial,
        wallClockMs: performance.now() - t0,
        attempts,
        slotIds: [s1.id, s2.id],
        userIds: [p1.userId, p2.userId],
        expectedSuccessCap: 2,
        isMultiSlotSingleBooking: true,
      });
    }
  }

  // --------------------------------------------------------------------------
  // E_iso: Isolation Level Comparison (READ COMMITTED vs REPEATABLE READ vs SERIALIZABLE)
  // Overlapping-snapshot contention via shared_barrier (30 trials each)
  // --------------------------------------------------------------------------
  console.log('Running E_iso (READ COMMITTED vs REPEATABLE READ vs SERIALIZABLE, 30 each)...');
  for (const iso of [
    { label: txIsoRC, prismaIso: Prisma.TransactionIsolationLevel.ReadCommitted },
    { label: txIsoRR, prismaIso: Prisma.TransactionIsolationLevel.RepeatableRead },
    { label: txIsoSer, prismaIso: Prisma.TransactionIsolationLevel.Serializable },
  ]) {
    for (let trial = 1; trial <= 30; trial++) {
      const slot = await createSyntheticSlot(workplace.id, 1);
      const [pNorm, pAi] = await createSyntheticPatients(2);
      const preExam = await createCompletedPreExamSession(pAi.userId);
      const barrier = createBarrier(2);
      const t0 = performance.now();
      const attempts = await Promise.all([
        runAttempt('iso-normal', 'CONVENTIONAL', async () => {
          const apt = await appointmentsServiceV1.create(
            pNorm.userId,
            { patientProfileId: pNorm.profileId, slotId: slot.id, idempotencyKey: randomUUID() } as any,
            undefined,
            { beforeLock: barrier, isolationLevel: iso.prismaIso },
          );
          return { appointmentId: apt.id };
        }),
        runAttempt('iso-ai', 'AI_PRE_EXAM', async () => {
          const apt = await preExamServiceV1.createAppointmentFromPreExam(
            pAi.userId,
            preExam.id,
            slot.id,
            pAi.profileId,
            { beforeLock: barrier, isolationLevel: iso.prismaIso },
          );
          return { appointmentId: apt.id };
        }),
      ]);

      await inspectAndRecord({
        scenario: 'E_iso_overlapping_snapshot',
        version: 'V1',
        mode: 'shared_barrier',
        isolationLevel: iso.label,
        capacity: 1,
        concurrency: 2,
        trial,
        wallClockMs: performance.now() - t0,
        attempts,
        slotIds: [slot.id],
        userIds: [pNorm.userId, pAi.userId],
        expectedSuccessCap: 1,
      });
    }
  }

  // --------------------------------------------------------------------------
  // E_cap: Multi-capacity validation (C=5, N=20 mixed, real integrated V1, 30 trials)
  // --------------------------------------------------------------------------
  console.log('Running E_cap (Real Integrated V1, C=5, N=20 mixed, 30 trials)...');
  for (let trial = 1; trial <= 30; trial++) {
    const slot = await createSyntheticSlot(workplace.id, 5);
    const pts = await createSyntheticPatients(20);
    const preExams = await Promise.all(pts.slice(10).map((p) => createCompletedPreExamSession(p.userId)));

    const t0 = performance.now();
    const attempts = await Promise.all(
      pts.map((p, idx) => {
        const isAi = idx >= 10;
        return runAttempt(isAi ? `cap5-ai-${idx}` : `cap5-conv-${idx}`, isAi ? 'AI_PRE_EXAM' : 'CONVENTIONAL', async () => {
          if (isAi) {
            const apt = await preExamServiceV1.createAppointmentFromPreExam(
              p.userId,
              preExams[idx - 10].id,
              slot.id,
              p.profileId,
            );
            return { appointmentId: apt.id };
          }
          const apt = await appointmentsServiceV1.create(p.userId, {
            patientProfileId: p.profileId,
            slotId: slot.id,
            idempotencyKey: randomUUID(),
          } as any);
          return { appointmentId: apt.id };
        });
      }),
    );

    await inspectAndRecord({
      scenario: 'E_cap_multi_capacity',
      version: 'V1',
      mode: 'mixed_concurrent',
      isolationLevel: txIsoRC,
      capacity: 5,
      concurrency: 20,
      trial,
      wallClockMs: performance.now() - t0,
      attempts,
      slotIds: [slot.id],
      userIds: pts.map((p) => p.userId),
      expectedSuccessCap: 5,
    });
  }

  // --------------------------------------------------------------------------
  // E_load + E_ablation (GUO) + E_occ_fixed (3 retries) + E_occ_tuned (10 retries + exp backoff+jitter)
  // --------------------------------------------------------------------------
  const loadConfigs: Array<{
    scenario: string;
    version: 'V1' | 'GUO' | 'OCC_FIXED' | 'OCC_TUNED';
    mode: string;
    capacity: number;
    concurrency: number;
    trials: number;
  }> = [
    { scenario: 'E_load_scaling', version: 'V1', mode: 'mixed_concurrent', capacity: 1, concurrency: 10, trials: 15 },
    { scenario: 'E_load_scaling', version: 'V1', mode: 'mixed_concurrent', capacity: 1, concurrency: 25, trials: 15 },
    { scenario: 'E_load_scaling', version: 'V1', mode: 'mixed_concurrent', capacity: 1, concurrency: 50, trials: 15 },
    { scenario: 'E_load_scaling', version: 'V1', mode: 'mixed_concurrent', capacity: 1, concurrency: 100, trials: 10 },
    { scenario: 'E_load_scaling', version: 'V1', mode: 'mixed_concurrent', capacity: 5, concurrency: 10, trials: 15 },
    { scenario: 'E_load_scaling', version: 'V1', mode: 'mixed_concurrent', capacity: 5, concurrency: 25, trials: 15 },
    { scenario: 'E_load_scaling', version: 'V1', mode: 'mixed_concurrent', capacity: 5, concurrency: 50, trials: 15 },
    { scenario: 'E_load_scaling', version: 'V1', mode: 'mixed_concurrent', capacity: 5, concurrency: 100, trials: 10 },
    { scenario: 'E_ablation_guo', version: 'GUO', mode: 'guarded_update_only', capacity: 5, concurrency: 10, trials: 15 },
    { scenario: 'E_ablation_guo', version: 'GUO', mode: 'guarded_update_only', capacity: 5, concurrency: 25, trials: 15 },
    { scenario: 'E_ablation_guo', version: 'GUO', mode: 'guarded_update_only', capacity: 5, concurrency: 50, trials: 15 },
    { scenario: 'E_occ_fixed', version: 'OCC_FIXED', mode: 'occ_cas_retry3_nobackoff', capacity: 5, concurrency: 10, trials: 15 },
    { scenario: 'E_occ_fixed', version: 'OCC_FIXED', mode: 'occ_cas_retry3_nobackoff', capacity: 5, concurrency: 25, trials: 15 },
    { scenario: 'E_occ_fixed', version: 'OCC_FIXED', mode: 'occ_cas_retry3_nobackoff', capacity: 5, concurrency: 50, trials: 15 },
    { scenario: 'E_occ_tuned', version: 'OCC_TUNED', mode: 'occ_cas_retry10_expjitter', capacity: 5, concurrency: 10, trials: 15 },
    { scenario: 'E_occ_tuned', version: 'OCC_TUNED', mode: 'occ_cas_retry10_expjitter', capacity: 5, concurrency: 25, trials: 15 },
    { scenario: 'E_occ_tuned', version: 'OCC_TUNED', mode: 'occ_cas_retry10_expjitter', capacity: 5, concurrency: 50, trials: 15 },
  ];

  for (const cfg of loadConfigs) {
    console.log(`Running ${cfg.scenario} ${cfg.version} C=${cfg.capacity} N=${cfg.concurrency} (${cfg.trials} trials)...`);
    for (let trial = 1; trial <= cfg.trials; trial++) {
      const slot = await createSyntheticSlot(workplace.id, cfg.capacity);
      const pts = await createSyntheticPatients(cfg.concurrency);
      const half = Math.floor(cfg.concurrency / 2);
      const preExams = await Promise.all(pts.slice(half).map((p) => createCompletedPreExamSession(p.userId)));

      const t0 = performance.now();
      const attempts = await Promise.all(
        pts.map((p, idx) => {
          const isAi = idx >= half;
          const channel: BookingChannel = isAi ? 'AI_PRE_EXAM' : 'CONVENTIONAL';

          if (cfg.version === 'V1') {
            return runAttempt(`v1-${idx}`, channel, async () => {
              if (isAi) {
                const apt = await preExamServiceV1.createAppointmentFromPreExam(
                  p.userId,
                  preExams[idx - half].id,
                  slot.id,
                  p.profileId,
                );
                return { appointmentId: apt.id };
              }
              const apt = await appointmentsServiceV1.create(p.userId, {
                patientProfileId: p.profileId,
                slotId: slot.id,
                idempotencyKey: randomUUID(),
              } as any);
              return { appointmentId: apt.id };
            });
          } else if (cfg.version === 'GUO') {
            return runAttempt(`guo-${idx}`, channel, async () => {
              const apt = await unifiedClaimService.createGuardedUpdateOnlyBooking({
                channel,
                userId: p.userId,
                patientProfileId: p.profileId,
                primarySlotId: slot.id,
                idempotencyKey: randomUUID(),
              });
              return { appointmentId: apt.id };
            });
          } else if (cfg.version === 'OCC_FIXED') {
            return runAttempt(`occ3-${idx}`, channel, async () => {
              const res = await unifiedClaimService.createOptimisticBooking(
                {
                  channel,
                  userId: p.userId,
                  patientProfileId: p.profileId,
                  primarySlotId: slot.id,
                  idempotencyKey: randomUUID(),
                },
                { maxRetries: 3 },
              );
              return { appointmentId: res.appointment.id, retries: res.retries };
            });
          } else {
            return runAttempt(`occ10b-${idx}`, channel, async () => {
              const res = await unifiedClaimService.createOptimisticBooking(
                {
                  channel,
                  userId: p.userId,
                  patientProfileId: p.profileId,
                  primarySlotId: slot.id,
                  idempotencyKey: randomUUID(),
                },
                { maxRetries: 10, backoffBaseMs: 2, jitter: true },
              );
              return { appointmentId: res.appointment.id, retries: res.retries };
            });
          }
        }),
      );

      await inspectAndRecord({
        scenario: cfg.scenario,
        version: cfg.version,
        mode: cfg.mode,
        isolationLevel: txIsoRC,
        capacity: cfg.capacity,
        concurrency: cfg.concurrency,
        trial,
        wallClockMs: performance.now() - t0,
        attempts,
        slotIds: [slot.id],
        userIds: pts.map((p) => p.userId),
        expectedSuccessCap: cfg.capacity,
      });
    }
  }

  const residualSlotsTotal = await prisma.appointmentSlot.count();
  const residualAppointmentsTotal = await prisma.appointment.count();
  const residualUsersTotal = await prisma.user.count();

  // Compute exact, mutually exclusive trial accounting directly from `allTrials`
  const v0BaselineTrials = allTrials.filter((t) => t.version === 'V0');
  const v1AllRuns = allTrials.filter((t) => t.version === 'V1');
  const v1OverdemandUnforced = v1AllRuns.filter(
    (t) =>
      t.concurrency > t.capacity &&
      t.mode !== 'matched_5ms_hold' &&
      t.mode !== 'normal_first' &&
      t.mode !== 'ai_first',
  );
  const v1ControlledOrderChecks = v1AllRuns.filter(
    (t) =>
      t.mode === 'matched_5ms_hold' ||
      t.mode === 'normal_first' ||
      t.mode === 'ai_first',
  );
  const v1SingleRequestAtomicity = v1AllRuns.filter((t) => t.concurrency === 1);
  const v1DeadlockRuns = v1AllRuns.filter((t) => t.scenario === 'E6b_multislot_deadlock');
  const comparatorRuns = allTrials.filter(
    (t) => t.version === 'GUO' || t.version === 'OCC_FIXED' || t.version === 'OCC_TUNED',
  );
  const barrierRuns = v1AllRuns.filter((t) => t.mode === 'shared_barrier');
  const barrierNormalWins = barrierRuns.reduce((s, r) => s + r.normalWins, 0);
  const barrierAiWins = barrierRuns.reduce((s, r) => s + r.aiWins, 0);

  const totals = {
    allScenariosTrials: allTrials.length,
    allScenariosCalls: allTrials.reduce((s, r) => s + r.calls, 0),
    v0BaselineTrials: v0BaselineTrials.length,
    v0BaselineCalls: v0BaselineTrials.reduce((s, r) => s + r.calls, 0),
    v1OverdemandUnforcedTrials: v1OverdemandUnforced.length,
    v1OverdemandUnforcedCalls: v1OverdemandUnforced.reduce((s, r) => s + r.calls, 0),
    v1OverdemandUnforcedOverCapacity: v1OverdemandUnforced.filter((r) => r.overCapacity).length,
    v1ControlledOrderTrials: v1ControlledOrderChecks.length,
    v1ControlledOrderCalls: v1ControlledOrderChecks.reduce((s, r) => s + r.calls, 0),
    v1ControlledOrderOverCapacity: v1ControlledOrderChecks.filter((r) => r.overCapacity).length,
    v1SingleRequestAtomicityTrials: v1SingleRequestAtomicity.length,
    v1SingleRequestAtomicityCalls: v1SingleRequestAtomicity.reduce((s, r) => s + r.calls, 0),
    v1DeadlockComparisonTrials: v1DeadlockRuns.length,
    v1DeadlockComparisonCalls: v1DeadlockRuns.reduce((s, r) => s + r.calls, 0),
    comparatorTrials: comparatorRuns.length,
    comparatorCalls: comparatorRuns.reduce((s, r) => s + r.calls, 0),
    barrierTotalTrials: barrierRuns.length,
    barrierNormalWins,
    barrierAiWins,
    barrierCombinedBinomialP: Number(binomialTwoSidedP(barrierNormalWins, barrierNormalWins + barrierAiWins).toFixed(6)),
  };

  const backendRoot = path.resolve(__dirname, '..');
  const hashedFiles = [
    'prisma/schema.prisma',
    'src/modules/appointments/appointments.service.ts',
    'src/modules/pre-exam/pre-exam.service.ts',
    'src/modules/appointments/unified-occupancy-claim.service.ts',
    'src/modules/schedules/slot-status.service.ts',
    'test/occupancy-paper-repro.harness.ts',
  ];
  const sourceHashes: Record<string, string> = {};
  for (const rel of hashedFiles) {
    const content = await readFile(path.join(backendRoot, rel));
    sourceHashes[rel] = createHash('sha256').update(content).digest('hex');
  }

  const summaries = summarizeScenarios(allTrials);
  const outDir = path.resolve(__dirname, '../../paper/supplementary');
  await mkdir(outDir, { recursive: true });

  const report = {
    experiment: 'NovaCare Unified Occupancy Control — Integrated V1 & Ablation Suite',
    generatedAt: new Date().toISOString(),
    environment: {
      nodeVersion: process.version,
      osPlatform: `${os.platform()} ${os.release()}`,
      cpuCount: os.cpus().length,
      prismaVersion: '6.2.1',
      schemaSyncCommand: 'npx prisma db push --force-reset --skip-generate',
      database: dbMeta.database,
      postgresVersionFull: dbMeta.version,
      postgresVersionShort: dbMeta.version.split(' ')[1],
      defaultTransactionIsolation: dbMeta.default_tx_isolation,
      effectiveTransactionIsolation: txIsoRC,
      testedIsolations: [txIsoRC, txIsoRR, txIsoSer],
      maxConnections: Number(dbMeta.max_connections),
      prismaConnectionLimit: Number(parsedUrl.searchParams.get('connection_limit')),
      prismaPoolTimeoutSec: Number(parsedUrl.searchParams.get('pool_timeout')),
      lockTimeout: dbMeta.lock_timeout,
      deadlockTimeout: dbMeta.deadlock_timeout,
      interTrialCleanup: 'Enabled (explicit per-trial entity deletion + residual verification)',
      postRunResidualRows: {
        appointmentSlots: residualSlotsTotal,
        appointments: residualAppointmentsTotal,
        users: residualUsersTotal,
      },
    },
    totals,
    sourceHashes,
    summaries,
    trials: allTrials,
  };

  await writeFile(path.join(outDir, 'PAPER_EXPERIMENT_RESULTS.json'), `${JSON.stringify(report, null, 2)}\n`);
  await writeFile(
    path.join(outDir, 'PAPER_EXPERIMENT_SUMMARY.json'),
    `${JSON.stringify({ environment: report.environment, totals, sourceHashes, summaries }, null, 2)}\n`,
  );

  const csvCols = [
    'scenario', 'version', 'mode', 'isolationLevel', 'capacity', 'concurrency', 'trial',
    'wallClockMs', 'calls', 'succeeded', 'dbCommittedAppointments', 'conflicts',
    'serializationErrors', 'deadlockErrors', 'otherErrors', 'totalRetries',
    'normalWins', 'aiWins', 'overCapacity', 'underUtilized', 'negativeBookedCount',
    'counterMismatch', 'membershipMismatch', 'slotStateInconsistent', 'residualRowsAfterCleanup',
    'latAllMeanMs', 'latAllP50Ms', 'latAllP95Ms',
    'latSuccessMeanMs', 'latSuccessP50Ms', 'latSuccessP95Ms',
    'latConflictMeanMs', 'latConflictP50Ms', 'latConflictP95Ms',
  ];
  const csvLines = [
    csvCols.join(','),
    ...allTrials.map((r) =>
      [
        r.scenario, r.version, r.mode, `"${r.isolationLevel}"`, r.capacity, r.concurrency, r.trial,
        r.wallClockMs.toFixed(2), r.calls, r.succeeded, r.dbCommittedAppointments, r.conflicts,
        r.serializationErrors, r.deadlockErrors, r.otherErrors, r.totalRetries,
        r.normalWins, r.aiWins, r.overCapacity, r.underUtilized, r.negativeBookedCount,
        r.counterMismatch, r.membershipMismatch, r.slotStateInconsistent, r.residualRowsAfterCleanup,
        mean(r.latenciesAllMs).toFixed(2), percentile(r.latenciesAllMs, 0.5).toFixed(2), percentile(r.latenciesAllMs, 0.95).toFixed(2),
        mean(r.latenciesSuccessMs).toFixed(2), percentile(r.latenciesSuccessMs, 0.5).toFixed(2), percentile(r.latenciesSuccessMs, 0.95).toFixed(2),
        mean(r.latenciesConflictMs).toFixed(2), percentile(r.latenciesConflictMs, 0.5).toFixed(2), percentile(r.latenciesConflictMs, 0.95).toFixed(2),
      ].join(','),
    ),
  ];
  await writeFile(path.join(outDir, 'PAPER_EXPERIMENT_TRIALS.csv'), `${csvLines.join('\r\n')}\r\n`);

  console.log('\n=== TOTALS ===');
  console.log(JSON.stringify(totals, null, 2));
  console.log('Residual rows after run:', report.environment.postRunResidualRows);
}

main()
  .catch((err) => {
    console.error(err?.stack || err);
    process.exitCode = 1;
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
