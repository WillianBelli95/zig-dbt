import { Cron, env } from "@cubos/kube-templates";
import { isPrd, metadata } from "./_config";

const AT_EVERY_12TH_HOUR = "30 */12 * * *";
const AT_EVERY_2ND_HOUR = "30 */2 * * *";
const AT_EVERY_6TH_HOUR = "0 */6 * * *";
const AT_VALIDATE = "40 23 * * *";
const AT_EVERY_HOUR = "30 * * * *";

export default [
  new Cron(metadata, {
    schedule: AT_EVERY_12TH_HOUR,
    disablePreemptibility: true,
    image: `${env.CI_REGISTRY_IMAGE}:v${env.CI_PIPELINE_ID}`,
    cpu: {
      request: isPrd ? "100m" : "20m",
      limit: isPrd ? "500m" : "200m",
    },
    memory: {
      request: "100Mi",
      limit: isPrd ? "700Mi" : "300Mi",
    },
    secretEnvs: ["env-aws"],
    backoffLimit: 0,
  }),
];
