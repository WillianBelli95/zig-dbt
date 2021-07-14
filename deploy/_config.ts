import { env, ObjectMeta } from "@cubos/kube-templates";

export const isPrd = env.CI_COMMIT_REF_NAME === "master";

export const metadata: ObjectMeta = {
  name: "dbt",
  namespace: `zig${
    env.CI_COMMIT_REF_NAME === "master" ? "" : `-${env.CI_COMMIT_REF_NAME}`
  }`,
};
