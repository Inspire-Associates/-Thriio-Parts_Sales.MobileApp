import { Body, Controller, Get, Post, Req, UseGuards } from '@nestjs/common';
import { JwtAuthGuard, type AuthedRequest } from '../auth/jwt-auth.guard.js';
import { PlaceOrderDto } from './dto/place-order.dto.js';
import { OrdersService } from './orders.service.js';

@Controller('orders')
@UseGuards(JwtAuthGuard)
export class OrdersController {
  constructor(private readonly orders: OrdersService) {}

  /** Checkout: the cart becomes an order. No payment yet. */
  @Post()
  place(@Req() request: AuthedRequest, @Body() body: PlaceOrderDto) {
    return this.orders.place(request.auth.sub, body);
  }

  /** Order history, kept with the account across logins. */
  @Get()
  list(@Req() request: AuthedRequest) {
    return this.orders.list(request.auth.sub);
  }
}
