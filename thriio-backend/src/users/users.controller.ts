import {
  Body,
  Controller,
  Get,
  HttpCode,
  HttpStatus,
  Patch,
  Req,
  UseGuards,
} from '@nestjs/common';
import { UpdateAddressesDto } from './dto/update-addresses.dto.js';
import { UpdateProfileDto } from './dto/update-profile.dto.js';
import { UpdateWorkshopDto } from './dto/update-workshop.dto.js';
import { JwtAuthGuard, type AuthedRequest } from '../auth/jwt-auth.guard.js';
import { apiError } from '../common/api-error.js';
import { toPublicUser, UsersService } from './users.service.js';

@Controller('users')
@UseGuards(JwtAuthGuard)
export class UsersController {
  constructor(private readonly users: UsersService) {}

  /** The signed-in user. */
  @Get('me')
  async me(@Req() request: AuthedRequest) {
    const user = await this.users.findById(request.auth.sub);
    if (!user) throw apiError(HttpStatus.UNAUTHORIZED, 'INVALID_TOKEN');
    return toPublicUser(user);
  }

  /** Everything the Account screens show, workshop details included. */
  @Get('me/account')
  async account(@Req() request: AuthedRequest) {
    const account = await this.users.findAccount(request.auth.sub);
    if (!account) throw apiError(HttpStatus.UNAUTHORIZED, 'INVALID_TOKEN');
    return account;
  }

  /** Changes the signed-in user's own workshop. */
  @Patch('me/workshop')
  @HttpCode(HttpStatus.OK)
  updateWorkshop(
    @Req() request: AuthedRequest,
    @Body() body: UpdateWorkshopDto,
  ) {
    return this.users.updateWorkshop(request.auth.sub, body);
  }

  /** A personal account's delivery and billing addresses. */
  @Patch('me/addresses')
  @HttpCode(HttpStatus.OK)
  updateAddresses(
    @Req() request: AuthedRequest,
    @Body() body: UpdateAddressesDto,
  ) {
    return this.users.updateAddresses(request.auth.sub, body);
  }

  @Patch('me')
  @HttpCode(HttpStatus.OK)
  async update(@Req() request: AuthedRequest, @Body() body: UpdateProfileDto) {
    const user = await this.users.updateProfile(request.auth.sub, body);
    return toPublicUser(user);
  }
}
