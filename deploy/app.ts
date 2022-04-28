import { Cron } from "@cubos/kube-templates";

console.log(
  new Cron(
    {
      name: "cron-job",
      namespace: "default",
    },
    {
      schedule: "* * * * * *",
      disablePreemptibility: true,
      image: "nginx:1.7.9",
      cpu: {
        request: "20m",
        limit: "200m",
      },
      memory: {
        request: "100Mi",
        limit: "300Mi",
      },
      backoffLimit: 0,
    }
  ).yaml
);
