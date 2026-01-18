import { Injectable } from "@nestjs/common";
import { PrismaService } from "../prisma/prisma.service";

import { ChatOpenAI } from "@langchain/openai";
import { StructuredOutputParser } from "@langchain/core/output_parsers";
import { z } from "zod";
import { SystemMessage, HumanMessage } from "@langchain/core/messages";

@Injectable()
export class RiskService {
  private llm = new ChatOpenAI({
    model: process.env.LLM_MODEL || "gpt-4o-mini",
    apiKey: process.env.OPENAI_API_KEY,
    temperature: 0.2,
  });

  constructor(private prisma: PrismaService) {}

  async scoreDealByDealIdOnChain(dealIdOnChain: number) {
    const deal = await this.prisma.deal.findUnique({ where: { dealIdOnChain } });
    if (!deal) throw new Error("Deal not found");

    const sellerDealsCount = await this.prisma.deal.count({
      where: { sellerWallet: deal.sellerWallet },
    });

    const clientDealsCount = await this.prisma.deal.count({
      where: { clientWallet: deal.clientWallet },
    });

    const lastSellerDeals = await this.prisma.deal.findMany({
      where: { sellerWallet: deal.sellerWallet },
      orderBy: { createdAt: "desc" },
      take: 5,
      select: { dealIdOnChain: true, amount: true, status: true, createdAt: true },
    });

    const schema = z.object({
      score: z.number().min(0).max(100),
      level: z.enum(["LOW", "MEDIUM", "HIGH"]),
      reasons: z.array(z.string()).min(1).max(6),
      recommendedAction: z.enum(["AUTO_APPROVE", "REVIEW_MANUALLY", "BLOCK"]),
    });

    const parser = StructuredOutputParser.fromZodSchema(schema);

    // ✅ IMPORTANT: We do NOT use ChatPromptTemplate here
    const systemText = [
      "You are a risk analyst for an escrow platform.",
      "Analyze the deal using ONLY the provided data.",
      "Return STRICT JSON following this schema:",
      parser.getFormatInstructions(),
      "Scoring guide:",
      "- HIGH: suspicious repetition, abnormal amounts, many rapid deals",
      "- MEDIUM: some anomalies, needs manual review",
      "- LOW: normal usage",
      "Be conservative: if unsure, choose MEDIUM with reasons.",
    ].join("\n");

    const userPayload = {
      deal: {
        dealIdOnChain: deal.dealIdOnChain,
        clientWallet: deal.clientWallet,
        sellerWallet: deal.sellerWallet,
        token: deal.token,
        amount: deal.amount,
        status: deal.status,
        createdAt: deal.createdAt,
      },
      aggregates: {
        sellerDealsCount,
        clientDealsCount,
        lastSellerDeals,
      },
    };

    const res = await this.llm.invoke([
      new SystemMessage(systemText),
      new HumanMessage(JSON.stringify(userPayload, null, 2)),
    ]);

    const text = typeof res.content === "string" ? res.content : JSON.stringify(res.content);
    const parsed = await parser.parse(text);

    const updated = await this.prisma.deal.update({
      where: { dealIdOnChain },
      data: {
        riskScore: parsed.score,
        riskLevel: parsed.level,
        riskReasons: parsed.reasons,
        riskUpdatedAt: new Date(),
      },
    });

    return { deal: updated, risk: parsed };
  }
}
