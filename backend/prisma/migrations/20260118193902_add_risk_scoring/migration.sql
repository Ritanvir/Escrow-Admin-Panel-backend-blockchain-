-- CreateEnum
CREATE TYPE "RiskLevel" AS ENUM ('LOW', 'MEDIUM', 'HIGH');

-- CreateEnum
CREATE TYPE "RiskAction" AS ENUM ('AUTO_APPROVE', 'REVIEW_MANUALLY', 'BLOCK');

-- AlterTable
ALTER TABLE "Deal" ADD COLUMN     "riskLevel" "RiskLevel",
ADD COLUMN     "riskReasons" JSONB,
ADD COLUMN     "riskRecommendedAction" "RiskAction",
ADD COLUMN     "riskScore" INTEGER,
ADD COLUMN     "riskUpdatedAt" TIMESTAMP(3);
