import { Body, Controller, HttpCode, Post } from '@nestjs/common';
import { AiService } from './ai.service';
import { ChatDto } from './chat.dto';

@Controller('chat')
export class ChatController {
  constructor(private readonly aiService: AiService) {}

  @Post()
  @HttpCode(200)
  async handleMessage(@Body() body: ChatDto) {
    const response = await this.aiService.generateResponse(
      body.userId,
      body.message,
      body.persona,
    );
    return { success: true, data: { response } };
  }
}
