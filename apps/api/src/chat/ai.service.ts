import { BadRequestException, HttpException, HttpStatus, Injectable, Logger } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import OpenAI from 'openai';
import { PrismaService } from '../prisma/prisma.service';
import { PERSONAS } from './personas';

const MEMORY_TRIGGER = /mening ismim|men yaxshi ko['’ʻ`]raman/i;

@Injectable()
export class AiService {
  private readonly logger = new Logger(AiService.name);
  private readonly openai: OpenAI | null;
  private readonly model: string;

  constructor(
    private readonly prisma: PrismaService,
    private readonly config: ConfigService,
  ) {
    const apiKey = this.config.get<string>('OPENAI_API_KEY');
    this.model = this.config.get<string>('OPENAI_MODEL') || 'gpt-4o';

    if (apiKey && !apiKey.includes('sizning')) {
      this.openai = new OpenAI({ apiKey, timeout: 30000, maxRetries: 2 });
    } else {
      this.openai = null;
      this.logger.warn('OPENAI_API_KEY sozlanmagan. apps/api/.env ichiga haqiqiy kalitni yozing.');
    }
  }

  async generateResponse(userId: string, rawMessage: string, persona?: string): Promise<string> {
    const message = rawMessage.trim();
    if (!message) {
      throw new BadRequestException("Xabar bo'sh bo'lishi mumkin emas");
    }
    if (!this.openai) {
      throw new HttpException(
        "AI xizmati sozlanmagan (OPENAI_API_KEY yo'q).",
        HttpStatus.SERVICE_UNAVAILABLE,
      );
    }

    // Foydalanuvchi bazada bo'lishi shart (foreign key xatosining oldini oladi)
    await this.prisma.user.upsert({
      where: { id: userId },
      update: {},
      create: { id: userId, email: `${userId}@local.myoffice`, password: 'no-login' },
    });

    if (persona && PERSONAS[persona]) {
      await this.prisma.userProfile.upsert({
        where: { userId },
        update: { activePersona: persona },
        create: { userId, activePersona: persona },
      });
    }

    const [profile, memories, recent] = await Promise.all([
      this.prisma.userProfile.findUnique({ where: { userId } }),
      this.prisma.aIMemory.findMany({ where: { userId }, orderBy: { createdAt: 'desc' }, take: 5 }),
      this.prisma.message.findMany({ where: { userId }, orderBy: { id: 'desc' }, take: 10 }),
    ]);

    const personaKey = profile && PERSONAS[profile.activePersona] ? profile.activePersona : 'secretary';
    const memoryContext =
      memories.length > 0
        ? "Foydalanuvchi haqida:\n" + memories.map((m) => `- ${m.content}`).join('\n')
        : "Foydalanuvchi haqida ma'lumot yo'q.";

    const history: OpenAI.Chat.Completions.ChatCompletionMessageParam[] = recent
      .reverse()
      .map((m) => ({
        role: m.role === 'assistant' ? ('assistant' as const) : ('user' as const),
        content: m.content,
      }));

    let reply = '';
    try {
      const completion = await this.openai.chat.completions.create({
        model: this.model,
        messages: [
          {
            role: 'system',
            content: `Siz MYOFFICE AI. Rol: ${personaKey}. Qoida: ${PERSONAS[personaKey]}\n\n${memoryContext}`,
          },
          ...history,
          { role: 'user', content: message },
        ],
        temperature: 0.7,
        max_tokens: 1000,
      });
      reply = completion.choices[0]?.message?.content?.trim() || '';
    } catch (err) {
      this.logger.error(`OpenAI xatosi: ${(err as Error).message}`);
      throw new HttpException(
        "AI hozir javob bera olmadi. Birozdan keyin qayta urinib ko'ring.",
        HttpStatus.BAD_GATEWAY,
      );
    }

    if (!reply) {
      throw new HttpException("AI bo'sh javob qaytardi.", HttpStatus.BAD_GATEWAY);
    }

    // Saqlash xatosi foydalanuvchiga javobni to'sib qo'ymasligi kerak
    try {
      await this.prisma.message.createMany({
        data: [
          { userId, role: 'user', content: message },
          { userId, role: 'assistant', content: reply },
        ],
      });
      if (MEMORY_TRIGGER.test(message)) {
        await this.prisma.aIMemory.create({
          data: { userId, content: message, category: 'preference' },
        });
      }
    } catch (err) {
      this.logger.error(`Saqlashda xato: ${(err as Error).message}`);
    }

    return reply;
  }
}
