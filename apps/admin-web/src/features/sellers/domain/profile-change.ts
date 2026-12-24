/** A seller's name / phone change waiting for an admin's approval. */
export interface ProfileChange {
  id: string;
  userId: string;
  email: string;
  current: { fullName: string; phone: string | null };
  requested: { fullName: string; phone: string };
  requestedAt: string;
}
