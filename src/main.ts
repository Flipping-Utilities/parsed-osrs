import "dotenv/config";
import { Logger } from "@nestjs/common";
import { NestFactory } from "@nestjs/core";
import { AppModule } from "./modules/app/app.module";

async function bootstrap() {
  const app = await NestFactory.createApplicationContext(AppModule);
  await app.init();
  // The whole pipeline runs in onModuleInit; exit once it is done so cron
  // runners (scripts/daily-publish.sh) can chain the next step.
  await app.close();
}
bootstrap().then(
  () => process.exit(0),
  (err) => {
    Logger.error(err, "Pipeline failed");
    process.exit(1);
  },
);

process
  .on("unhandledRejection", (reason, p) => {
    Logger.error(reason, "Unhandled Rejection at Promise", JSON.stringify(p));
  })
  .on("uncaughtException", (err) => {
    Logger.error(err, "Uncaught Exception thrown");
    process.exit(1);
  });
