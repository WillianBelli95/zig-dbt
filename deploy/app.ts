import { Cron, env } from "@cubos/kube-templates";
import { isPrd, metadata } from "./_config";

const AT_14_30 = "30 14 * * *";
const AT_EVERY_12TH_HOUR = "0 */12 * * *"
const AT_VALIDATE = "45 17 * * *"

export default [
  new Cron(metadata, {
    schedule: AT_VALIDATE,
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
  }),
];
