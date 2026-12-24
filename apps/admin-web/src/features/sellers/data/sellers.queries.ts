import {
  keepPreviousData,
  useMutation,
  useQuery,
  useQueryClient,
} from "@tanstack/react-query";
import type { DocumentType, SellerApplication } from "../domain/seller";
import { sellersApi, type SellerListQuery } from "./sellers.api";

export const sellersKey = ["sellers"] as const;
const listKey = (q: SellerListQuery) => [...sellersKey, "list", q] as const;
const detailKey = (id: string) => [...sellersKey, "detail", id] as const;

export const useSellers = (query: SellerListQuery) =>
  useQuery({
    queryKey: listKey(query),
    queryFn: () => sellersApi.list(query),
    placeholderData: keepPreviousData,
  });

export const useSeller = (id: string) =>
  useQuery({ queryKey: detailKey(id), queryFn: () => sellersApi.get(id) });

/** Every decision answers with the updated application: show it, and refresh the lists. */
function useDecision<V>(
  id: string,
  run: (vars: V) => Promise<SellerApplication>,
) {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: run,
    onSuccess: (application) => {
      qc.setQueryData(detailKey(id), application);
      void qc.invalidateQueries({ queryKey: [...sellersKey, "list"] });
    },
    // Someone else decided meanwhile (INVALID_STATUS): show what is true now.
    onError: () => void qc.invalidateQueries({ queryKey: detailKey(id) }),
  });
}

export const useReviewDocument = (id: string) =>
  useDecision(
    id,
    (v: {
      type: DocumentType;
      decision: "APPROVED" | "REJECTED";
      reason?: string;
    }) => sellersApi.reviewDocument(id, v.type, v.decision, v.reason),
  );

export const useApproveSeller = (id: string) =>
  useDecision(id, () => sellersApi.approve(id));

export const useRejectSeller = (id: string) =>
  useDecision(id, (reason: string) => sellersApi.reject(id, reason));
