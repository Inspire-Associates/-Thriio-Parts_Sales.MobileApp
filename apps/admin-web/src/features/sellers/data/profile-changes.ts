import {
  keepPreviousData,
  useMutation,
  useQuery,
  useQueryClient,
} from "@tanstack/react-query";
import { api, postJson } from "@/core/api/client";
import type { ProfileChange } from "../domain/profile-change";

const base = "/admin/profile-changes";
const key = ["profile-changes"] as const;

export const useProfileChanges = () =>
  useQuery({
    queryKey: key,
    queryFn: () => api<{ items: ProfileChange[] }>(base),
    placeholderData: keepPreviousData,
  });

/** Approving or refusing removes the request from the queue. */
function useDecision(run: (id: string, reason?: string) => Promise<unknown>) {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: ({ id, reason }: { id: string; reason?: string }) =>
      run(id, reason),
    onSettled: () => void qc.invalidateQueries({ queryKey: key }),
  });
}

export const useApproveProfileChange = () =>
  useDecision((id) => postJson(`${base}/${id}/approve`));

export const useRejectProfileChange = () =>
  useDecision((id, reason) => postJson(`${base}/${id}/reject`, { reason }));
