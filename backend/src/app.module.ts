import { Module } from "@nestjs/common";
import { PrismaModule } from "./prisma/prisma.module";
import { BlockchainModule } from "./blockchain/blockchain.module";
import { DealsModule } from "./deals/deals.module";
import { AdminModule } from "./admin/admin.module";
import { RiskModule } from "./risk/risk.module";

@Module({
  imports: [PrismaModule, BlockchainModule, DealsModule, AdminModule, RiskModule],
})
export class AppModule {}
