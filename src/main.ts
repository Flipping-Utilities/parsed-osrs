import "dotenv/config";
import { Logger } from "@nestjs/common";
import { NestFactory } from "@nestjs/core";
import { AppModule } from "./modules/app/app.module";
import {
  EXIT_STEPS_FAILED,
  getFailedSteps,
  recordStepFailure,
  summarizeFailures,
} from "./utils/pipeline-status";

async function bootstrap() {
  const app = await NestFactory.createApplicationContext(AppModule);
  await app.init();
  // The whole pipeline runs in onModuleInit; exit once it is done so cron
  // runners (scripts/daily-publish.sh) can chain the next step.
  await app.close();
}
bootstrap().then(
  () => {
    // Exit codes: 0 = every step succeeded, 2 = the pipeline finished but a
    // step failed (or a promise rejected unhandled), 1 = the pipeline crashed.
    const failed = getFailedSteps();
    if (failed.length > 0) {
      Logger.error(summarizeFailures(failed));
      process.exit(EXIT_STEPS_FAILED);
    }
    Logger.log(summarizeFailures(failed));
    process.exit(0);
  },
  (err) => {
    Logger.error(err, "Pipeline failed");
    process.exit(1);
  },
);

process
  .on("unhandledRejection", (reason, p) => {
    Logger.error(reason, "Unhandled Rejection at Promise", JSON.stringify(p));
    // Some work was silently dropped: let the run finish, but fail it.
    recordStepFailure("unhandledRejection");
  })
  .on("uncaughtException", (err) => {
    Logger.error(err, "Uncaught Exception thrown");
    process.exit(1);
  });
