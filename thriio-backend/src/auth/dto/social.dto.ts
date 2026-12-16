import { IsIn, IsNotEmpty, IsString, MaxLength } from 'class-validator';

export class GoogleLoginDto {
  @IsString()
  @IsNotEmpty()
  @MaxLength(4096)
  idToken: string;
}

export class RegisterSocialDto {
  @IsIn(['google'])
  provider: 'google';

  @IsString()
  @IsNotEmpty()
  @MaxLength(4096)
  idToken: string;
}

export class RefreshDto {
  @IsString()
  @IsNotEmpty()
  @MaxLength(512)
  refreshToken: string;
}
