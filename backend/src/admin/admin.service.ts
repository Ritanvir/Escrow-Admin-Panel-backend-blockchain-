import { Injectable } from "@nestjs/common";
import { BlockchainService } from "../blockchain/blockchain.service";
import { DealsService } from "../deals/deals.service";
import { DealStatus } from "@prisma/client";

@Injectable()
export class AdminService {
  constructor(private chain: BlockchainService, private deals: DealsService) {}

  async release(dealIdOnChain: number) {
    const tx = await this.chain.escrow.adminRelease(dealIdOnChain);
    const receipt = await tx.wait();

    await this.deals.updateStatus(dealIdOnChain, DealStatus.RELEASED, {
      txRelease: receipt.hash,
    });

    return { ok: true, txHash: receipt.hash };
  }

  async refund(dealIdOnChain: number) {
    const tx = await this.chain.escrow.adminRefund(dealIdOnChain);
    const receipt = await tx.wait();

    await this.deals.updateStatus(dealIdOnChain, DealStatus.REFUNDED, {
      txRefund: receipt.hash,
    });

    return { ok: true, txHash: receipt.hash };
  }
}
