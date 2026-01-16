import { Module } from "@nestjs/common";
import { PrismaModule } from "./prisma/prisma.module";
import { BlockchainModule } from "./blockchain/blockchain.module";
import { DealsModule } from "./deals/deals.module";
import { AdminModule } from "./admin/admin.module";

@Module({
  imports: [PrismaModule, BlockchainModule, DealsModule, AdminModule],
})
export class AppModule {}
