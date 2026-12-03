import { randomUUID } from 'crypto';
import {
  ConflictException,
  ForbiddenException,
  Injectable,
  NotFoundException,
} from '@nestjs/common';
import { Appointment, AppointmentStatus, Prisma, SlotStatus } from '@prisma/client';
import { PrismaService } from '@/database/prisma.service';
import { SlotStatusService } from '../schedules/slot-status.service';

export type BookingChannel = 'CONVENTIONAL' | 'AI_PRE_EXAM';

export interface UnifiedClaimHooks {
  /** Optional barrier invoked inside the transaction immediately before acquiring row locks. */
  beforeLock?: () => Promise<void>;
  /** Optional hook invoked immediately after acquiring row locks (test-only ordering control). */
  afterLock?: () => Promise<void>;
  /** Optional hook invoked between acquiring lock 1 and lock 2 in multi-slot deadlock tests (E6b). */
  betweenLocks?: () => Promise<void>;
  /** Test-only flag to disable deterministic lock sorting in E6b deadlock baseline. */
  disableLockSorting?: boolean;
  /** Test-only explicit lock acquisition order (preserves time order for contiguity validation). */
  lockOrderOverride?: string[];
  /** Optional fault-injection hook invoked after the first slot counter update (E6 rollback test). */
  injectFaultAfterFirstClaim?: boolean;
  /** Transaction isolation level (default: ReadCommitted). */
  isolationLevel?: Prisma.TransactionIsolationLevel;
}

export interface ClaimSlotRow {
  id: string;
  doctorWorkplaceId: string;
  date: Date | null;
  startTime: Date;
  endTime: Date;
  capacity: number;
  bookedCount: number;
  isAvailable: boolean;
  isActive: boolean;
  status: SlotStatus;
  version: number;
}

export interface ComparatorBookingRequest {
  channel: BookingChannel;
  userId: string;
  patientProfileId: string;
  primarySlotId: string;
  preExamSessionId?: string;
  idempotencyKey?: string;
}

export interface OptimisticOptions {
  maxRetries: number;
  backoffBaseMs?: number;
  jitter?: boolean;
}

export interface OptimisticResult {
  appointment: Appointment;
  retries: number;
}

/**
 * V1 Unified Occupancy Claim Service (Integrated into AppointmentsService and PreExamService).
 *
 * Centralizes slot-capacity serialization inside the caller's PostgreSQL transaction:
 *   T = L (stable-order FOR UPDATE) U V (post-lock validation) U C (guarded update)
 *       U A (appointment insert) U H (history insert) U M (membership insert)
 *       U R (canonical slot-status resolution)
 *
 * Also provides experimental ablation/baseline comparators (Guarded-UPDATE-only,
 * OCC fixed-retry, OCC exponential backoff+jitter) on the identical schema.
 */
@Injectable()
export class UnifiedOccupancyClaimService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly slotStatusService: SlotStatusService,
  ) {}

  /**
   * Core V1 primitive (Phases L, V, C):
   * 1. Acquires FOR UPDATE row locks in deterministic ascending ID order (unless disabled for E6b).
   * 2. Revalidates freshly committed row states and multi-slot contiguity after lock acquisition.
   * 3. Executes conditional guarded UPDATE (bookedCount < capacity AND active/available) BEFORE insert.
   */
  async lockAndClaimSlots(
    tx: Prisma.TransactionClient,
    orderedByTimeSlotIds: string[],
    hooks?: UnifiedClaimHooks,
  ): Promise<ClaimSlotRow[]> {
    const uniqueIds = [...new Set(orderedByTimeSlotIds)];
    const lockOrderIds = hooks?.lockOrderOverride
      ? hooks.lockOrderOverride
      : hooks?.disableLockSorting
        ? uniqueIds
        : [...uniqueIds].sort((a, b) => a.localeCompare(b));

    if (hooks?.beforeLock) {
      await hooks.beforeLock();
    }

    // L: Acquire row-level exclusive locks in deterministic order q_1 < q_2 < ... < q_k
    const lockedById = new Map<string, ClaimSlotRow>();
    for (let i = 0; i < lockOrderIds.length; i++) {
      const slotId = lockOrderIds[i];
      const rows = await tx.$queryRawUnsafe<ClaimSlotRow[]>(
        `SELECT id, "doctorWorkplaceId", date, "startTime", "endTime",
                capacity, "bookedCount", status, "isActive", "isAvailable", version
         FROM "appointment_slots"
         WHERE id = $1
         FOR UPDATE`,
        slotId,
      );
      if (!rows || rows.length === 0) {
        throw new NotFoundException(`Appointment slot ${slotId} does not exist`);
      }
      lockedById.set(slotId, rows[0]);

      if (i === 0 && lockOrderIds.length > 1 && hooks?.betweenLocks) {
        await hooks.betweenLocks();
      }
    }

    if (hooks?.afterLock) {
      await hooks.afterLock();
    }

    // V: Post-lock revalidation on freshly committed row state
    const orderedLockedSlots = orderedByTimeSlotIds.map((id) => lockedById.get(id)!);
    for (let i = 0; i < orderedLockedSlots.length; i++) {
      const slot = orderedLockedSlots[i];
      if (
        !slot.isActive ||
        !slot.isAvailable ||
        slot.status !== SlotStatus.AVAILABLE ||
        slot.bookedCount >= slot.capacity
      ) {
        throw new ConflictException({
          statusCode: 409,
          message: 'Khung giờ này vừa được đặt bởi bệnh nhân khác. Vui lòng chọn khung giờ khác.',
        });
      }
      if (i > 0) {
        const prevEnd = new Date(orderedLockedSlots[i - 1].endTime).getTime();
        const currStart = new Date(slot.startTime).getTime();
        if (prevEnd !== currStart) {
          throw new ConflictException('Khung giờ không liên tiếp');
        }
      }
    }

    // C: Guarded occupancy counter update BEFORE appointment insertion
    const updatedSlots: ClaimSlotRow[] = [];
    for (let i = 0; i < lockOrderIds.length; i++) {
      const slotId = lockOrderIds[i];
      const updated = await tx.$queryRawUnsafe<ClaimSlotRow[]>(
        `UPDATE "appointment_slots"
         SET "bookedCount" = "bookedCount" + 1,
             "version" = "version" + 1,
             "updatedAt" = NOW()
         WHERE id = $1
           AND "bookedCount" < capacity
           AND "isActive" = true
           AND "isAvailable" = true
           AND status = 'AVAILABLE'::"SlotStatus"
         RETURNING id, "doctorWorkplaceId", date, "startTime", "endTime",
                   capacity, "bookedCount", status, "isActive", "isAvailable", version`,
        slotId,
      );
      if (!updated || updated.length !== 1) {
        throw new ConflictException({
          statusCode: 409,
          message: 'Guarded occupancy claim rejected due to capacity or availability change',
        });
      }
      updatedSlots.push(updated[0]);

      if (i === 0 && hooks?.injectFaultAfterFirstClaim) {
        throw new Error('INJECTED_FAULT_AFTER_FIRST_SLOT_CLAIM');
      }
    }

    return updatedSlots;
  }

  /**
   * Core V1 primitive (Phases M, R):
   * Inserts unified AppointmentSlotBooking membership rows and resolves canonical SlotStatus.
   */
  async recordMembershipsAndResolveStatus(
    tx: Prisma.TransactionClient,
    appointmentId: string,
    orderedByTimeSlotIds: string[],
    updatedSlots: ClaimSlotRow[],
  ): Promise<void> {
    // M: Membership rows insertion (unified across both channels)
    for (const slotId of orderedByTimeSlotIds) {
      await tx.appointmentSlotBooking.create({
        data: {
          appointmentId,
          slotId,
        },
      });
    }

    // R: Canonical slot-status resolution inside the same transaction
    for (const updatedSlot of updatedSlots) {
      const newStatus = await this.slotStatusService.resolveStatus(tx, updatedSlot);
      await tx.appointmentSlot.update({
        where: { id: updatedSlot.id },
        data: {
          status: newStatus,
          isAvailable: newStatus === SlotStatus.AVAILABLE,
        },
      });
    }
  }

  private generateComparatorCode(prefix: string): string {
    return `${prefix}-${randomUUID().replace(/-/g, '').slice(0, 12).toUpperCase()}`;
  }

  /**
   * Ablation Comparator 1: Guarded-UPDATE-Only (NO SELECT ... FOR UPDATE).
   * Tests whether a standalone atomic SQL guarded UPDATE suffices for single-slot safety
   * and compares its latency/throughput against V1 (FOR UPDATE + revalidation + guarded UPDATE).
   */
  async createGuardedUpdateOnlyBooking(req: ComparatorBookingRequest): Promise<Appointment> {
    const profile = await this.prisma.patientProfile.findFirst({
      where: { id: req.patientProfileId, userId: req.userId, deletedAt: null },
      select: { id: true },
    });
    if (!profile) {
      throw new ForbiddenException('Unauthorized patient profile');
    }

    return this.prisma.$transaction(
      async (tx) => {
        const updated = await tx.$queryRawUnsafe<ClaimSlotRow[]>(
          `UPDATE "appointment_slots"
           SET "bookedCount" = "bookedCount" + 1,
               "version" = "version" + 1,
               "updatedAt" = NOW()
           WHERE id = $1
             AND "bookedCount" < capacity
             AND "isActive" = true
             AND "isAvailable" = true
             AND status = 'AVAILABLE'::"SlotStatus"
           RETURNING id, "doctorWorkplaceId", date, "startTime", "endTime",
                     capacity, "bookedCount", status, "isActive", "isAvailable", version`,
          req.primarySlotId,
        );
        if (!updated || updated.length !== 1) {
          throw new ConflictException({
            statusCode: 409,
            message: 'Guarded-UPDATE-only claim rejected (slot full or unavailable)',
          });
        }

        const workplace = await tx.doctorWorkplace.findUnique({
          where: { id: updated[0].doctorWorkplaceId },
          select: { consultationFee: true },
        });
        const fee = Number(workplace?.consultationFee) || 0;
        const initialStatus =
          req.channel === 'AI_PRE_EXAM' ? AppointmentStatus.AWAITING_PAYMENT : AppointmentStatus.PENDING;

        const apt = await tx.appointment.create({
          data: {
            bookingCode: this.generateComparatorCode('GUO'),
            patientProfileId: req.patientProfileId,
            slotId: req.primarySlotId,
            userId: req.userId,
            status: initialStatus,
            totalPrice: fee,
            consultationFee: fee,
            serviceFee: 0,
            idempotencyKey: req.idempotencyKey ?? randomUUID(),
            expiresAt: new Date(Date.now() + 15 * 60_000),
          },
        });

        await tx.appointmentStatusHistory.create({
          data: { appointmentId: apt.id, status: initialStatus, note: 'Guarded-UPDATE-only ablation' },
        });

        await this.recordMembershipsAndResolveStatus(tx, apt.id, [req.primarySlotId], updated);
        return apt;
      },
      { isolationLevel: Prisma.TransactionIsolationLevel.ReadCommitted, maxWait: 15_000, timeout: 30_000 },
    );
  }

  /**
   * Baseline Comparator 2: Optimistic Concurrency Control (OCC) via `version` CAS.
   * Supports both fixed-retry (no backoff) and tuned exponential-backoff+jitter configurations.
   */
  async createOptimisticBooking(
    req: ComparatorBookingRequest,
    options: OptimisticOptions,
  ): Promise<OptimisticResult> {
    const profile = await this.prisma.patientProfile.findFirst({
      where: { id: req.patientProfileId, userId: req.userId, deletedAt: null },
      select: { id: true },
    });
    if (!profile) {
      throw new ForbiddenException('Unauthorized patient profile');
    }

    let retries = 0;
    while (true) {
      try {
        const appointment = await this.prisma.$transaction(
          async (tx) => {
            const slot = await tx.appointmentSlot.findUnique({
              where: { id: req.primarySlotId },
              include: { doctorWorkplace: { select: { consultationFee: true } } },
            });
            if (!slot) {
              throw new NotFoundException('Appointment slot does not exist');
            }
            if (
              !slot.isActive ||
              !slot.isAvailable ||
              slot.status !== SlotStatus.AVAILABLE ||
              slot.bookedCount >= slot.capacity
            ) {
              throw new ConflictException({
                statusCode: 409,
                message: 'Slot full or unavailable (OCC read check)',
              });
            }

            const updated = await tx.$queryRawUnsafe<ClaimSlotRow[]>(
              `UPDATE "appointment_slots"
               SET "bookedCount" = "bookedCount" + 1,
                   "version" = "version" + 1,
                   "updatedAt" = NOW()
               WHERE id = $1
                 AND "version" = $2
                 AND "bookedCount" < capacity
                 AND "isActive" = true
                 AND "isAvailable" = true
                 AND status = 'AVAILABLE'::"SlotStatus"
               RETURNING id, "doctorWorkplaceId", date, "startTime", "endTime",
                         capacity, "bookedCount", status, "isActive", "isAvailable", version`,
              slot.id,
              slot.version,
            );

            if (!updated || updated.length !== 1) {
              const err: any = new ConflictException({
                statusCode: 409,
                message: 'OCC_VERSION_CONFLICT',
              });
              err.isOccVersionConflict = true;
              throw err;
            }

            const fee = Number(slot.doctorWorkplace?.consultationFee) || 0;
            const initialStatus =
              req.channel === 'AI_PRE_EXAM' ? AppointmentStatus.AWAITING_PAYMENT : AppointmentStatus.PENDING;

            const apt = await tx.appointment.create({
              data: {
                bookingCode: this.generateComparatorCode('OCC'),
                patientProfileId: req.patientProfileId,
                slotId: req.primarySlotId,
                userId: req.userId,
                status: initialStatus,
                totalPrice: fee,
                consultationFee: fee,
                serviceFee: 0,
                idempotencyKey: req.idempotencyKey ?? randomUUID(),
                expiresAt: new Date(Date.now() + 15 * 60_000),
              },
            });

            await tx.appointmentStatusHistory.create({
              data: { appointmentId: apt.id, status: initialStatus, note: 'OCC comparator' },
            });

            await this.recordMembershipsAndResolveStatus(tx, apt.id, [req.primarySlotId], updated);
            return apt;
          },
          { isolationLevel: Prisma.TransactionIsolationLevel.ReadCommitted, maxWait: 15_000, timeout: 30_000 },
        );

        return { appointment, retries };
      } catch (err: any) {
        if (err?.isOccVersionConflict && retries < options.maxRetries) {
          retries++;
          if (options.backoffBaseMs && options.backoffBaseMs > 0) {
            const expDelay = Math.min(80, options.backoffBaseMs * Math.pow(2, retries - 1));
            const delayMs = options.jitter ? Math.random() * expDelay : expDelay;
            await new Promise((r) => setTimeout(r, delayMs));
          }
          continue;
        }
        err.occRetries = retries;
        throw err;
      }
    }
  }
}
