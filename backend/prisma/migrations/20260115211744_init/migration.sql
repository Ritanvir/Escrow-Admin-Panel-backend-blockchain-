-- CreateEnum
CREATE TYPE "DealStatus" AS ENUM ('CREATED', 'FUNDED', 'COMPLETED', 'RELEASED', 'REFUNDED', 'DISPUTED');

-- CreateTable
CREATE TABLE "Deal" (
    "id" TEXT NOT NULL,
    "dealIdOnChain" INTEGER NOT NULL,
    "clientWallet" TEXT NOT NULL,
    "sellerWallet" TEXT NOT NULL,
    "token" TEXT NOT NULL,
    "amount" TEXT NOT NULL,
    "status" "DealStatus" NOT NULL DEFAULT 'CREATED',
    "txCreate" TEXT,
    "txFund" TEXT,
    "txComplete" TEXT,
    "txRelease" TEXT,
    "txRefund" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Deal_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "Deal_dealIdOnChain_key" ON "Deal"("dealIdOnChain");
