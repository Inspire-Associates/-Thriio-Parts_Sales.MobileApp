import { HttpStatus, Injectable } from '@nestjs/common';
import { apiError } from '../common/api-error.js';
import type { Prisma } from '../generated/prisma/client.js';
import { PrismaService } from '../prisma/prisma.service.js';
import { toAddressJson } from '../users/users.service.js';
import { findPart } from './catalog.js';
import type { PlaceOrderDto } from './dto/place-order.dto.js';

const orderInclude = {
  items: { orderBy: { name: 'asc' } },
} satisfies Prisma.OrderInclude;

type OrderWithItems = Prisma.OrderGetPayload<{ include: typeof orderInclude }>;

/** What the app shows. Internal ids of the lines stay on the server. */
function toOrderView(order: OrderWithItems) {
  return {
    id: order.id,
    orderNumber: `TH-${String(order.orderNumber).padStart(6, '0')}`,
    status: order.status,
    currency: order.currency,
    totalCents: order.totalCents,
    deliveryAddress: order.deliveryAddress,
    billingAddress: order.billingAddress,
    createdAt: order.createdAt,
    items: order.items.map((item) => ({
      partId: item.partId,
      name: item.name,
      vehicle: item.vehicle,
      unitPriceCents: item.unitPriceCents,
      quantity: item.quantity,
    })),
  };
}

@Injectable()
export class OrdersService {
  constructor(private readonly prisma: PrismaService) {}

  async place(userId: string, dto: PlaceOrderDto) {
    const user = await this.prisma.user.findUnique({
      where: { id: userId },
      include: { workshop: true },
    });
    if (!user) throw apiError(HttpStatus.UNAUTHORIZED, 'INVALID_TOKEN');
    if (user.role === 'SELLER') {
      throw apiError(
        HttpStatus.FORBIDDEN,
        'FORBIDDEN',
        'Seller accounts cannot buy parts',
      );
    }

    // The same part twice in the cart is one line.
    const quantities = new Map<string, number>();
    for (const line of dto.items) {
      quantities.set(
        line.partId,
        (quantities.get(line.partId) ?? 0) + line.quantity,
      );
    }

    const lines = [...quantities].map(([partId, quantity]) => {
      const part = findPart(partId);
      if (!part) {
        throw apiError(
          HttpStatus.BAD_REQUEST,
          'UNKNOWN_PART',
          'A part in the cart is no longer available',
          { partId },
        );
      }
      return {
        partId,
        name: part.name,
        vehicle: part.vehicle,
        unitPriceCents: part.priceCents,
        quantity: Math.min(quantity, 99),
      };
    });

    const saved = user.workshop ?? user;
    const deliveryAddress = dto.deliveryAddress
      ? toAddressJson(dto.deliveryAddress)
      : saved.deliveryAddress;
    const billingAddress = dto.billingAddress
      ? toAddressJson(dto.billingAddress)
      : (saved.billingAddress ?? deliveryAddress);

    if (!deliveryAddress || !billingAddress) {
      throw apiError(
        HttpStatus.BAD_REQUEST,
        'ADDRESS_REQUIRED',
        'Add a delivery address first',
      );
    }

    const order = await this.prisma.order.create({
      data: {
        userId,
        totalCents: lines.reduce(
          (total, line) => total + line.unitPriceCents * line.quantity,
          0,
        ),
        deliveryAddress,
        billingAddress,
        items: { create: lines },
      },
      include: orderInclude,
    });
    return toOrderView(order);
  }

  /** The signed-in buyer's orders, newest first. */
  async list(userId: string) {
    const orders = await this.prisma.order.findMany({
      where: { userId },
      orderBy: { createdAt: 'desc' },
      include: orderInclude,
      take: 100,
    });
    return orders.map(toOrderView);
  }
}
