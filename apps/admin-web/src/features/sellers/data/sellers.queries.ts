import { useMutation, useQuery, useQueryClient } from '@tanstack/react-query';
import { sellersApi } from './sellers.api';
import { toSeller } from './sellers.mapper';

export const sellersKey = ['sellers'] as const;

export const useSellers = (status?: string) =>
  useQuery({
    queryKey: [...sellersKey, status],
    queryFn: async () => (await sellersApi.list(status)).items.map(toSeller),
  });

export const useApproveSeller = () => {
  const qc = useQueryClient();
  return useMutation({
    mutationFn: sellersApi.approve,
    onSuccess: () => qc.invalidateQueries({ queryKey: sellersKey }),
  });
};
