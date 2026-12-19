import { IsIn, IsNotEmpty, IsOptional, IsString, Matches, MaxLength } from 'class-validator';
import { PERSONA_KEYS } from './personas';

export class ChatDto {
  @IsString()
  @Matches(/^[\w-]{1,100}$/, { message: "userId noto'g'ri formatda" })
  userId: string;

  @IsString()
  @IsNotEmpty()
  @MaxLength(4000)
  message: string;

  @IsOptional()
  @IsIn(PERSONA_KEYS)
  persona?: string;
}
