-- AlterTable
ALTER TABLE "WorkshopProfile" ADD COLUMN     "authorizedIdContentType" TEXT,
ADD COLUMN     "authorizedIdFileName" TEXT,
ADD COLUMN     "authorizedIdKey" TEXT,
ADD COLUMN     "authorizedIdSize" INTEGER,
ADD COLUMN     "authorizedIdStatus" "DocumentStatus",
ADD COLUMN     "authorizedIdUploadedAt" TIMESTAMP(3);
