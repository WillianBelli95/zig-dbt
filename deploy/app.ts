import { Cron, env } from "@cubos/kube-templates";
import { isPrd, metadata } from "./_config";

const AT_05_07 = "25 14 * * *";

export default [
  new Cron(metadata, {
    schedule: AT_05_07,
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
