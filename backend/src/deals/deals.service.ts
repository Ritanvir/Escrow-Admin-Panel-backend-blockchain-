import { Injectable } from "@nestjs/common";
import { PrismaService } from "../prisma/prisma.service";
import { DealStatus } from "@prisma/client";

@Injectable()
export class DealsService {
  constructor(private prisma: PrismaService) {}

  create(dto: {
    dealIdOnChain: number;
    clientWallet: string;
    sellerWallet: string;
    token: string;
    amount: string;
    txCreate?: string;
  }) {
    return this.prisma.deal.create({
      data: {
        dealIdOnChain: dto.dealIdOnChain,
        clientWallet: dto.clientWallet,
        sellerWallet: dto.sellerWallet,
        token: dto.token,
        amount: dto.amount,
        txCreate: dto.txCreate,
        status: DealStatus.CREATED,
      },
    });
  }

  getByDealIdOnChain(dealIdOnChain: number) {
    return this.prisma.deal.findUnique({ where: { dealIdOnChain } });
  }

  list() {
    return this.prisma.deal.findMany({ orderBy: { createdAt: "desc" } });
  }

  updateStatus(dealIdOnChain: number, status: DealStatus, patch: Record<string, any> = {}) {
    return this.prisma.deal.update({
      where: { dealIdOnChain },
      data: { status, ...patch },
    });
  }
}
