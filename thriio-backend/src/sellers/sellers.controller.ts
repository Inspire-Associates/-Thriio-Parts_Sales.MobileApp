import {
  Body,
  Controller,
  Delete,
  Get,
  Header,
  HttpCode,
  HttpStatus,
  Param,
  Patch,
  Post,
  Put,
  Query,
  Req,
  StreamableFile,
  UploadedFile,
  UseGuards,
  UseInterceptors,
} from '@nestjs/common';
import { FileInterceptor } from '@nestjs/platform-express';
import { Throttle } from '@nestjs/throttler';
import { JwtAuthGuard, type AuthedRequest } from '../auth/jwt-auth.guard.js';
import { TokenService } from '../auth/token.service.js';
import { apiError } from '../common/api-error.js';
import {
  RegisterSellerDto,
  SubmitSellerDto,
  UpdateSellerDto,
} from './dto/seller.dto.js';
import { DOCUMENT_SLUGS, SellersService } from './sellers.service.js';

interface UploadedDocument {
  buffer: Buffer;
  originalname?: string;
}

const upload = FileInterceptor('file', {
  limits: { fileSize: 10 * 1024 * 1024, files: 1, fields: 0 },
});

function documentType(slug: string) {
  const type = DOCUMENT_SLUGS[slug];
  if (!type) throw apiError(HttpStatus.NOT_FOUND, 'NOT_FOUND');
  return type;
}

/** "Save & Continue" on Business Details: creates the account. */
@Controller('auth/register')
export class SellerRegistrationController {
  constructor(
    private readonly sellers: SellersService,
    private readonly tokens: TokenService,
  ) {}

  @Post('seller')
  @HttpCode(HttpStatus.CREATED)
  @Throttle({ default: { limit: 10, ttl: 60_000 } })
  async register(@Body() body: RegisterSellerDto) {
    const claims = await this.tokens.readOnboardingToken(
      body.verificationToken,
    );
    if (claims.email !== body.email) {
      throw apiError(
        HttpStatus.UNAUTHORIZED,
        'INVALID_TOKEN',
        'The email does not match the verified email',
      );
    }

    const user = await this.sellers.create(claims.email, body, claims.identity);
    return this.tokens.issueSession(user);
  }
}

/** The signed-in seller's own application. */
@Controller('sellers/me')
@UseGuards(JwtAuthGuard)
export class SellersController {
  constructor(private readonly sellers: SellersService) {}

  @Get()
  application(@Req() request: AuthedRequest) {
    return this.sellers.application(request.auth.sub);
  }

  @Patch()
  update(@Req() request: AuthedRequest, @Body() body: UpdateSellerDto) {
    return this.sellers.update(request.auth.sub, body);
  }

  @Put('documents/:type')
  @Throttle({ default: { limit: 20, ttl: 60_000 } })
  @UseInterceptors(upload)
  uploadDocument(
    @Req() request: AuthedRequest,
    @Param('type') slug: string,
    @UploadedFile() file?: UploadedDocument,
  ) {
    const type = documentType(slug);
    if (!file) {
      throw apiError(
        HttpStatus.BAD_REQUEST,
        'INVALID_FILE',
        'Attach the file as "file"',
      );
    }
    return this.sellers.uploadDocument(request.auth.sub, type, file);
  }

  @Delete('documents/:type')
  removeDocument(@Req() request: AuthedRequest, @Param('type') slug: string) {
    return this.sellers.removeDocument(request.auth.sub, documentType(slug));
  }

  @Post('documents/:type/link')
  @HttpCode(HttpStatus.OK)
  link(@Req() request: AuthedRequest, @Param('type') slug: string) {
    return this.sellers.documentLink(request.auth.sub, documentType(slug));
  }

  @Post('submit')
  @HttpCode(HttpStatus.OK)
  submit(@Req() request: AuthedRequest, @Body() body: SubmitSellerDto) {
    return this.sellers.submit(request.auth.sub, body);
  }
}

/** Opens a document from a short-lived link (see documentLink). */
@Controller('sellers/documents')
export class SellerDocumentFileController {
  constructor(private readonly sellers: SellersService) {}

  @Get('file')
  @Header('Cache-Control', 'private, no-store')
  @Header('X-Content-Type-Options', 'nosniff')
  async file(@Query('token') token = '') {
    const { stream, document } = await this.sellers.openDocument(token);

    return new StreamableFile(stream, {
      type: document.contentType,
      disposition: `inline; filename="${document.fileName.replace(/"/g, '')}"`,
    });
  }
}
