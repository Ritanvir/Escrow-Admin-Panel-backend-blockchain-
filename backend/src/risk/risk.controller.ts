import {
  BadRequestException,
  Controller,
  Get,
  InternalServerErrorException,
  NotFoundException,
  Param,
  Post,
} from "@nestjs/common";
import { RiskService } from "./risk.service";
import { PrismaService } from "../prisma/prisma.service";

@Controller("deals")
export class RiskController {
  constructor(private readonly risk: RiskService, private readonly prisma: PrismaService) {}

  private parseId(dealIdOnChain: string) {
    const id = Number(dealIdOnChain);
    if (!Number.isFinite(id) || id <= 0) {
      throw new BadRequestException("dealIdOnChain must be a positive number");
    }
    return id;
  }

  @Get(":dealIdOnChain/risk")
  async getRisk(@Param("dealIdOnChain") dealIdOnChain: string) {
    const id = this.parseId(dealIdOnChain);

    const deal = await this.prisma.deal.findUnique({ where: { dealIdOnChain: id } });
    if (!deal) throw new NotFoundException("Deal not found");

    return {
      dealIdOnChain: deal.dealIdOnChain,
      riskScore: deal.riskScore ?? null,
      riskLevel: deal.riskLevel ?? null,
      riskReasons: deal.riskReasons ?? [],
      riskRecommendedAction: deal.riskRecommendedAction ?? null,
      riskUpdatedAt: deal.riskUpdatedAt ?? null,
    };
  }

  @Post(":dealIdOnChain/risk/rescore")
  async rescore(@Param("dealIdOnChain") dealIdOnChain: string) {
    const id = this.parseId(dealIdOnChain);

    try {
      return await this.risk.scoreDealByDealIdOnChain(id);
    } catch (e: any) {
      // Nest console এ stacktrace দেখতে চাইলে এটা খুব কাজে দেয়
      console.error("Risk rescore failed:", e);

      // user-friendly message
      throw new InternalServerErrorException(e?.message || "Risk scoring failed");
    }
  }
}
