/*
  Warnings:

  - The `riskLevel` column on the `Deal` table would be dropped and recreated. This will lead to data loss if there is data in the column.
  - The `riskReasons` column on the `Deal` table would be dropped and recreated. This will lead to data loss if there is data in the column.
  - The `riskRecommendedAction` column on the `Deal` table would be dropped and recreated. This will lead to data loss if there is data in the column.

*/
-- AlterTable
ALTER TABLE "Deal" DROP COLUMN "riskLevel",
ADD COLUMN     "riskLevel" TEXT,
DROP COLUMN "riskReasons",
ADD COLUMN     "riskReasons" TEXT[] DEFAULT ARRAY[]::TEXT[],
DROP COLUMN "riskRecommendedAction",
ADD COLUMN     "riskRecommendedAction" TEXT;

-- DropEnum
DROP TYPE "RiskAction";

-- DropEnum
DROP TYPE "RiskLevel";
