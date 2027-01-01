# Changelog

## [0.49.0](https://github.com/dan-petty/infra/compare/v0.48.0...v0.49.0) (2027-01-01)


### Features

* **charts:** add signed-images, to run only images with proof ([#728](https://github.com/dan-petty/infra/issues/728)) ([ae0341a](https://github.com/dan-petty/infra/commit/ae0341a2672faca83f033d0b7e0ae80ba67d2c55))

## [0.48.0](https://github.com/dan-petty/infra/compare/v0.47.3...v0.48.0) (2027-01-01)


### Features

* **k8s:** add an agent sandbox base with attack tests ([#722](https://github.com/dan-petty/infra/issues/722)) ([1cc5104](https://github.com/dan-petty/infra/commit/1cc5104ef308717f56d72409a932c0a26c312d7d))

## [0.47.3](https://github.com/dan-petty/infra/compare/v0.47.2...v0.47.3) (2026-12-31)


### Bug Fixes

* **tf:** enforce OpenTofu minimum version in .tofu files ([#717](https://github.com/dan-petty/infra/issues/717)) ([911e0f8](https://github.com/dan-petty/infra/commit/911e0f806f866ddb9deca7fe51bbc58256f81bb7))

## [0.47.2](https://github.com/dan-petty/infra/compare/v0.47.1...v0.47.2) (2026-12-30)


### Bug Fixes

* **tf:** renew the GCP-0057 judgment to 2027-02-02 ([#704](https://github.com/dan-petty/infra/issues/704)) ([10fe730](https://github.com/dan-petty/infra/commit/10fe7300f80f6e6d99da84a85556ec01227730d8))

## [0.47.1](https://github.com/dan-petty/infra/compare/v0.47.0...v0.47.1) (2026-12-29)


### Performance Improvements

* **helm:** raise trivy-operator default scan job CPU limit to 2 ([#701](https://github.com/dan-petty/infra/issues/701)) ([58cbb3a](https://github.com/dan-petty/infra/commit/58cbb3a1cf1f5f43ddd455a7784a5d00e8a3bf08)), refs [#700](https://github.com/dan-petty/infra/issues/700)

## [0.47.0](https://github.com/dan-petty/infra/compare/v0.46.3...v0.47.0) (2026-12-28)


### Features

* **gvisor:** add a platform option to the gVisor role ([#694](https://github.com/dan-petty/infra/issues/694)) ([445cc60](https://github.com/dan-petty/infra/commit/445cc6066541f71d7dd3b3b971feaf280b1976d5)), refs [#693](https://github.com/dan-petty/infra/issues/693)

## [0.46.3](https://github.com/dan-petty/infra/compare/v0.46.2...v0.46.3) (2026-12-28)


### Bug Fixes

* **ci:** read the Application schema from the devtools image ([#688](https://github.com/dan-petty/infra/issues/688)) ([e6f837e](https://github.com/dan-petty/infra/commit/e6f837eee366463b607c44ea7902ac0496ccb591))

## [0.46.2](https://github.com/dan-petty/infra/compare/v0.46.1...v0.46.2) (2026-12-28)


### Bug Fixes

* **deps:** update searxng/searxng Docker tag to v2026.12.26-b034a411c ([#675](https://github.com/dan-petty/infra/issues/675)) ([873e6ec](https://github.com/dan-petty/infra/commit/873e6ecefe3e29dcf87e6baf3e7475c9e33d8a40))

## [0.46.1](https://github.com/dan-petty/infra/compare/v0.46.0...v0.46.1) (2026-12-25)


### Bug Fixes

* **tf:** create a repository with a first commit ([#664](https://github.com/dan-petty/infra/issues/664)) ([20b53ae](https://github.com/dan-petty/infra/commit/20b53ae519dcf4d9aa0735a6cbcc95b72f41a727)), refs [#663](https://github.com/dan-petty/infra/issues/663)

## [0.46.0](https://github.com/dan-petty/infra/compare/v0.45.1...v0.46.0) (2026-12-25)


### Features

* **ansible:** add nvproxy options to the gvisor role ([#656](https://github.com/dan-petty/infra/issues/656)) ([2c0e778](https://github.com/dan-petty/infra/commit/2c0e7785ad72b13e57f6c8ef752ca9d68c4d645f)), refs [#643](https://github.com/dan-petty/infra/issues/643)

## [0.45.1](https://github.com/dan-petty/infra/compare/v0.45.0...v0.45.1) (2026-12-24)


### Bug Fixes

* **ansible:** pass the mount annotations of a pod to runsc ([#654](https://github.com/dan-petty/infra/issues/654)) ([7a006a3](https://github.com/dan-petty/infra/commit/7a006a30f42d9cfc07a286451d8e8fae9fc4e3d6)), refs [#653](https://github.com/dan-petty/infra/issues/653)

## [0.45.0](https://github.com/dan-petty/infra/compare/v0.44.4...v0.45.0) (2026-12-24)


### Features

* **helm:** limit the public route hosts of a service tenant ([#651](https://github.com/dan-petty/infra/issues/651)) ([0de6e3c](https://github.com/dan-petty/infra/commit/0de6e3ced45de17e7ca0d18441c668d42dc169ed)), refs [#647](https://github.com/dan-petty/infra/issues/647)
* **tf:** let a public route opt out of DNS management ([#649](https://github.com/dan-petty/infra/issues/649)) ([beab457](https://github.com/dan-petty/infra/commit/beab457b520598c0679c5f98549493fc4ef1d46a)), refs [#648](https://github.com/dan-petty/infra/issues/648)

## [0.44.4](https://github.com/dan-petty/infra/compare/v0.44.3...v0.44.4) (2026-12-23)


### Bug Fixes

* **helm:** turn off the usage reports of Pyroscope ([#639](https://github.com/dan-petty/infra/issues/639)) ([e1458af](https://github.com/dan-petty/infra/commit/e1458aff23b1122c8805ec5a3eed758632a68bba))

## [0.44.3](https://github.com/dan-petty/infra/compare/v0.44.2...v0.44.3) (2026-12-22)


### Bug Fixes

* **deps:** update searxng/searxng Docker tag to v2026.12.22-3d7dbb6a3 ([#635](https://github.com/dan-petty/infra/issues/635)) ([b4f2dde](https://github.com/dan-petty/infra/commit/b4f2ddee287804b25bb9fc35770bace22d19e76a))
* **deps:** update valkey/valkey Docker digest to 63acba1 ([#633](https://github.com/dan-petty/infra/issues/633)) ([69eb96c](https://github.com/dan-petty/infra/commit/69eb96c2038bdb93fa6540afd1e06b3f6ae6373a))

## [0.44.2](https://github.com/dan-petty/infra/compare/v0.44.1...v0.44.2) (2026-12-22)


### Bug Fixes

* new environment leaves wait_timer drift ([#626](https://github.com/dan-petty/infra/issues/626)) ([6fd6109](https://github.com/dan-petty/infra/commit/6fd6109e1e3d74287412e82d27a2e570147d0a36))

## [0.44.1](https://github.com/dan-petty/infra/compare/v0.44.0...v0.44.1) (2026-12-21)


### Bug Fixes

* **ansible:** report no change for the apt cache and NVIDIA key tasks ([#616](https://github.com/dan-petty/infra/issues/616)) ([d4b32a8](https://github.com/dan-petty/infra/commit/d4b32a8a522de3d58f5a60108f45f6f5249463ad)), refs [#615](https://github.com/dan-petty/infra/issues/615)

## [0.44.0](https://github.com/dan-petty/infra/compare/v0.43.0...v0.44.0) (2026-12-21)


### Features

* **helm:** label tenant namespaces with their repository ([#606](https://github.com/dan-petty/infra/issues/606)) ([a462806](https://github.com/dan-petty/infra/commit/a462806857afadbe5316de090b9ae8d74c2d603d))


### Bug Fixes

* **helm:** lower the runner listener memory request and limit ([#608](https://github.com/dan-petty/infra/issues/608)) ([6ad7f17](https://github.com/dan-petty/infra/commit/6ad7f17f3e167c406bd808ae8f459802a0acb242)), closes [#579](https://github.com/dan-petty/infra/issues/579)
* **k8s:** let the agentgateway controller write its events ([#607](https://github.com/dan-petty/infra/issues/607)) ([b1b308d](https://github.com/dan-petty/infra/commit/b1b308d0daed2eec5ce8403d0315901d94ef0f55)), closes [#589](https://github.com/dan-petty/infra/issues/589)

## [0.43.0](https://github.com/dan-petty/infra/compare/v0.42.1...v0.43.0) (2026-12-21)


### Features

* **k8s:** remove the public Traefik pieces ([#601](https://github.com/dan-petty/infra/issues/601)) ([ccfc97d](https://github.com/dan-petty/infra/commit/ccfc97dbb7da0538c18380d1fbf06a0b1c67293d)), closes [#600](https://github.com/dan-petty/infra/issues/600)

## [0.42.1](https://github.com/dan-petty/infra/compare/v0.42.0...v0.42.1) (2026-12-21)


### Bug Fixes

* **deps:** update kubernetes-sigs/gateway-api to v1.7.1 ([#597](https://github.com/dan-petty/infra/issues/597)) ([e202409](https://github.com/dan-petty/infra/commit/e20240944f58d481a073925f024a218710fcca86))
* **deps:** update searxng/searxng Docker tag to v2026.12.20-a2522c85b ([#598](https://github.com/dan-petty/infra/issues/598)) ([083a4e9](https://github.com/dan-petty/infra/commit/083a4e9c525cd6ab900e8291733fd78e20d9efe5))

## [0.42.0](https://github.com/dan-petty/infra/compare/v0.41.1...v0.42.0) (2026-12-21)


### Features

* **k8s:** limit the public Gateway with v1.8.1 functions ([#594](https://github.com/dan-petty/infra/issues/594)) ([1c81fbd](https://github.com/dan-petty/infra/commit/1c81fbde57c6ae50cfc4e0b1df626980e636c72f)), closes [#593](https://github.com/dan-petty/infra/issues/593)

## [0.41.1](https://github.com/dan-petty/infra/compare/v0.41.0...v0.41.1) (2026-12-19)


### Bug Fixes

* **k8s:** set no default response headers on the private Gateway ([#591](https://github.com/dan-petty/infra/issues/591)) ([eb274f5](https://github.com/dan-petty/infra/commit/eb274f58b9c955b2b8688cea3b17ddf398de4428)), closes [#590](https://github.com/dan-petty/infra/issues/590)

## [0.41.0](https://github.com/dan-petty/infra/compare/v0.40.4...v0.41.0) (2026-12-19)


### Features

* **k8s:** add agentgateway and Gateway API bases ([#587](https://github.com/dan-petty/infra/issues/587)) ([d2124a9](https://github.com/dan-petty/infra/commit/d2124a9ef3dbc1df0e98c6b51bf3ad3797b4863c)), closes [#586](https://github.com/dan-petty/infra/issues/586)

## [0.40.4](https://github.com/dan-petty/infra/compare/v0.40.3...v0.40.4) (2026-12-18)


### Bug Fixes

* **deps:** update k8s base images ([#580](https://github.com/dan-petty/infra/issues/580)) ([91c26df](https://github.com/dan-petty/infra/commit/91c26df347379ee50a5bb274dcd38a239870a420))
* **deps:** update playwright to v1.66.1 ([#581](https://github.com/dan-petty/infra/issues/581)) ([f2bd171](https://github.com/dan-petty/infra/commit/f2bd171dd354d5ee2d13965610da1901ee31edfd))

## [0.40.3](https://github.com/dan-petty/infra/compare/v0.40.2...v0.40.3) (2026-12-17)


### Bug Fixes

* **ansible:** record TokenReview requests in the K3s audit ([#568](https://github.com/dan-petty/infra/issues/568)) ([3da2ab5](https://github.com/dan-petty/infra/commit/3da2ab59f3b31857deb88ebec53c83767f10574d))

## [0.40.2](https://github.com/dan-petty/infra/compare/v0.40.1...v0.40.2) (2026-12-17)


### Bug Fixes

* **deps:** update k8s base images ([#569](https://github.com/dan-petty/infra/issues/569)) ([52f9b8a](https://github.com/dan-petty/infra/commit/52f9b8ab145dd20334430d113bf4866cf8bca623))

## [0.40.1](https://github.com/dan-petty/infra/compare/v0.40.0...v0.40.1) (2026-12-16)


### Bug Fixes

* **valkey:** let the pod group read the data files ([#563](https://github.com/dan-petty/infra/issues/563)) ([a706a2a](https://github.com/dan-petty/infra/commit/a706a2a1aff435604144f03a32dcaa640ec7a664)), closes [#562](https://github.com/dan-petty/infra/issues/562)

## [0.40.0](https://github.com/dan-petty/infra/compare/v0.39.6...v0.40.0) (2026-12-15)


### Features

* **docs:** publish Vue/Hummingbird GitHub Pages site ([#550](https://github.com/dan-petty/infra/issues/550)) ([bc77137](https://github.com/dan-petty/infra/commit/bc771372a8ef21cccc5c73121c4a26a842805a17))


### Bug Fixes

* **helm:** use OCI repository for open-webui test chart ([#553](https://github.com/dan-petty/infra/issues/553)) ([e181788](https://github.com/dan-petty/infra/commit/e181788e90a229b111b31d995324c50de3490722))

## [0.39.6](https://github.com/dan-petty/infra/compare/v0.39.5...v0.39.6) (2026-12-13)


### Bug Fixes

* **deps:** update searxng/searxng Docker tag to v2026.12.12-782b59810 ([#529](https://github.com/dan-petty/infra/issues/529)) ([de245e6](https://github.com/dan-petty/infra/commit/de245e6d468704753cb82e47c2eae22346d4e8f1))

## [0.39.5](https://github.com/dan-petty/infra/compare/v0.39.4...v0.39.5) (2026-12-12)


### Bug Fixes

* **deps:** update k8s base images ([#524](https://github.com/dan-petty/infra/issues/524)) ([a8c3015](https://github.com/dan-petty/infra/commit/a8c3015ae64f30bcd2c5cc7208c8fa2af3eb6405))

## [0.39.4](https://github.com/dan-petty/infra/compare/v0.39.3...v0.39.4) (2026-12-11)


### Bug Fixes

* **tf:** refuse a Pages source with the workflow build type ([#521](https://github.com/dan-petty/infra/issues/521)) ([b43661c](https://github.com/dan-petty/infra/commit/b43661ce7d5bc86cfb25b04211681500bd21295e))

## [0.39.3](https://github.com/dan-petty/infra/compare/v0.39.2...v0.39.3) (2026-12-10)


### Bug Fixes

* **helm:** fix otel-ingest collector batch, memory_limiter and OTTL ([#517](https://github.com/dan-petty/infra/issues/517)) ([b6b8918](https://github.com/dan-petty/infra/commit/b6b891899d18f2cc30a724b4455c196c411b38fb)), closes [#516](https://github.com/dan-petty/infra/issues/516)

## [0.39.2](https://github.com/dan-petty/infra/compare/v0.39.1...v0.39.2) (2026-12-10)


### Bug Fixes

* **helm:** drop allowCrossNamespace from the Ingress provider ([#509](https://github.com/dan-petty/infra/issues/509)) ([4cac209](https://github.com/dan-petty/infra/commit/4cac209c40fdbea439f3afad238f2c69df02f79c))

## [0.39.1](https://github.com/dan-petty/infra/compare/v0.39.0...v0.39.1) (2026-12-10)


### Bug Fixes

* **ansible:** stop UFW block lines for IPv4 pod-to-pod traffic ([#507](https://github.com/dan-petty/infra/issues/507)) ([199a91b](https://github.com/dan-petty/infra/commit/199a91bb522e896f770b761de4667ea4f7c2a3da))
* **helm:** turn off the grafana dashboard sidecar reload ([#511](https://github.com/dan-petty/infra/issues/511)) ([32551aa](https://github.com/dan-petty/infra/commit/32551aae3074725eb04f1f5483a22d14dd3b705d))

## [0.39.0](https://github.com/dan-petty/infra/compare/v0.38.1...v0.39.0) (2026-12-10)


### Features

* **ansible:** harden k3s server, agent, kubelet, and audit policy ([#502](https://github.com/dan-petty/infra/issues/502)) ([07c2617](https://github.com/dan-petty/infra/commit/07c2617c74922f7c40b83e04b9956cfd3eb5b7a8)), closes [#499](https://github.com/dan-petty/infra/issues/499)
* **k8s:** add public ingress, otel-ingest, and admission guard bases ([#501](https://github.com/dan-petty/infra/issues/501)) ([03b8d40](https://github.com/dan-petty/infra/commit/03b8d408f54763e6715235058a4bbdcef282fcc4)), closes [#498](https://github.com/dan-petty/infra/issues/498)
* **tf:** add cloudflare-public-ingress OpenTofu module ([#500](https://github.com/dan-petty/infra/issues/500)) ([e4ffcf8](https://github.com/dan-petty/infra/commit/e4ffcf8a1514624315f757d203807a35fedb0233)), closes [#497](https://github.com/dan-petty/infra/issues/497)

## [0.38.1](https://github.com/dan-petty/infra/compare/v0.38.0...v0.38.1) (2026-12-09)


### Bug Fixes

* **ci:** resolve the Copier conflicts of the template v0.11.0 update ([ce291de](https://github.com/dan-petty/infra/commit/ce291de09f2104fbafc05acfcde7cbe1146f3d67)), closes [#492](https://github.com/dan-petty/infra/issues/492)
* **ci:** resolve the Copier conflicts of the template v0.11.0 update ([#493](https://github.com/dan-petty/infra/issues/493)) ([ce291de](https://github.com/dan-petty/infra/commit/ce291de09f2104fbafc05acfcde7cbe1146f3d67))

## [0.38.0](https://github.com/dan-petty/infra/compare/v0.37.0...v0.38.0) (2026-12-08)


### Features

* **k8s:** standardize monitoring scrape component and grafana sidecar ([#486](https://github.com/dan-petty/infra/issues/486)) ([01408d3](https://github.com/dan-petty/infra/commit/01408d3b55764d05e9034d212debfdbed7345456)), closes [#485](https://github.com/dan-petty/infra/issues/485)

## [0.37.0](https://github.com/dan-petty/infra/compare/v0.36.9...v0.37.0) (2026-12-08)


### Features

* **helm:** add k8up and longhorn templates and extend trivyignore ([#482](https://github.com/dan-petty/infra/issues/482)) ([1a63c5e](https://github.com/dan-petty/infra/commit/1a63c5e16d40091ef5e56c462ed85df0dfbe4558))
* **helm:** keep pod label series of kube-state-metrics ([#474](https://github.com/dan-petty/infra/issues/474)) ([6a67936](https://github.com/dan-petty/infra/commit/6a67936c23a7f03b424f73f4dc87b7394348b0cc))
* **templates:** add shared Helm templates and Ansible roles ([#480](https://github.com/dan-petty/infra/issues/480)) ([7e8c838](https://github.com/dan-petty/infra/commit/7e8c8383d9535f3e3d29482e8df6dc69f8ebf4f1))
* **tf:** declare Pages, collaborators and bind checks ([#473](https://github.com/dan-petty/infra/issues/473)) ([4fe71d3](https://github.com/dan-petty/infra/commit/4fe71d3430db19052f85220ed8a85d1d56df9a78))

## [0.36.9](https://github.com/dan-petty/infra/compare/v0.36.8...v0.36.9) (2026-12-08)


### Bug Fixes

* **security:** enforce network policy with Cilium in the azure-aks module ([#450](https://github.com/dan-petty/infra/issues/450)) ([1d58312](https://github.com/dan-petty/infra/commit/1d583120346aee646f0c11346eb239ef05a6b813))

## [0.36.8](https://github.com/dan-petty/infra/compare/v0.36.7...v0.36.8) (2026-12-08)


### Bug Fixes

* **tf:** require the check CI gate in the ruleset main of ([#451](https://github.com/dan-petty/infra/issues/451)) ([097e656](https://github.com/dan-petty/infra/commit/097e6566ca824901b817e85402cf9734fde4edb9))

## [0.36.7](https://github.com/dan-petty/infra/compare/v0.36.6...v0.36.7) (2026-12-08)


### Bug Fixes

* **deps:** leave the template caller labels.yml to copier ([#457](https://github.com/dan-petty/infra/issues/457)) ([73c5a1b](https://github.com/dan-petty/infra/commit/73c5a1b8bc10742254b9b643a4bbd789e7352d30))

## [0.36.6](https://github.com/dan-petty/infra/compare/v0.36.5...v0.36.6) (2026-12-08)


### Bug Fixes

* **security:** enforce NetworkPolicy in the gcp-gke and aws-eks ([#461](https://github.com/dan-petty/infra/issues/461)) ([a19c430](https://github.com/dan-petty/infra/commit/a19c43005465f7e285270b0ddec158fa4e0cc073))

## [0.36.5](https://github.com/dan-petty/infra/compare/v0.36.4...v0.36.5) (2026-12-08)


### Bug Fixes

* **deps:** stop digest pins that the argocd manager cannot write ([#460](https://github.com/dan-petty/infra/issues/460)) ([486ab3e](https://github.com/dan-petty/infra/commit/486ab3e7a9ab9d43c29b6f95586f41ed294202ca))

## [0.36.4](https://github.com/dan-petty/infra/compare/v0.36.3...v0.36.4) (2026-12-07)


### Bug Fixes

* **deps:** update searxng/searxng Docker tag to v2026.12.6-fb4f59582 ([#453](https://github.com/dan-petty/infra/issues/453)) ([3fad6f1](https://github.com/dan-petty/infra/commit/3fad6f1f40c968ce244333b758cc387446672d1e))

## [0.36.3](https://github.com/dan-petty/infra/compare/v0.36.2...v0.36.3) (2026-12-05)


### Bug Fixes

* **deps:** update valkey/valkey Docker digest to 89a978d ([#440](https://github.com/dan-petty/infra/issues/440)) ([ec1ea38](https://github.com/dan-petty/infra/commit/ec1ea38f603785bcfab483743fbf3a637f8f4a3f))
* release a base image bump so consumers can take it ([#431](https://github.com/dan-petty/infra/issues/431)) ([6930377](https://github.com/dan-petty/infra/commit/6930377d509bc6d72d97b8c5d98bfcb7ea97413c))

## [0.36.2](https://github.com/dan-petty/infra/compare/v0.36.1...v0.36.2) (2026-12-04)


### Bug Fixes

* **helm:** double the Prometheus rule-loader memory limit ([#433](https://github.com/dan-petty/infra/issues/433)) ([c7fbe9b](https://github.com/dan-petty/infra/commit/c7fbe9be68e3d1078f956734596dce621f528b90))

## [0.36.1](https://github.com/dan-petty/infra/compare/v0.36.0...v0.36.1) (2026-12-04)


### Bug Fixes

* **deps:** pin k8s image digests only when tagged ([#422](https://github.com/dan-petty/infra/issues/422)) ([409ba49](https://github.com/dan-petty/infra/commit/409ba494b17ed856488c1451bd79bc9fb0f62fe0))

## [0.36.0](https://github.com/dan-petty/infra/compare/v0.35.1...v0.36.0) (2026-12-03)


### Features

* **helm:** keep the endpoint address series of KSM ([#394](https://github.com/dan-petty/infra/issues/394)) ([7db4c6b](https://github.com/dan-petty/infra/commit/7db4c6bd2cd45345e103d0f03edfb0f51b8f3dbb)), closes [#387](https://github.com/dan-petty/infra/issues/387)

## [0.35.1](https://github.com/dan-petty/infra/compare/v0.35.0...v0.35.1) (2026-12-03)


### Bug Fixes

* **spec:** split the long requirement of github-repository-module ([#391](https://github.com/dan-petty/infra/issues/391)) ([44eca21](https://github.com/dan-petty/infra/commit/44eca211633625bfbe0e897949cd434ff91c88c0))

## [0.35.0](https://github.com/dan-petty/infra/compare/v0.34.0...v0.35.0) (2026-12-03)


### Features

* **tf:** import the other public repositories ([#385](https://github.com/dan-petty/infra/issues/385)) ([9abda74](https://github.com/dan-petty/infra/commit/9abda74a01d915a09329a063126269d5396b6744)), closes [#243](https://github.com/dan-petty/infra/issues/243)

## [0.34.0](https://github.com/dan-petty/infra/compare/v0.33.0...v0.34.0) (2026-12-03)


### Features

* **tf:** write the live rulesets in the repository module ([#383](https://github.com/dan-petty/infra/issues/383)) ([7798b72](https://github.com/dan-petty/infra/commit/7798b72ab344c2624c61e54216b9e8cf00c21e1f)), closes [#381](https://github.com/dan-petty/infra/issues/381)

## [0.33.0](https://github.com/dan-petty/infra/compare/v0.32.0...v0.33.0) (2026-12-03)


### Features

* **tf:** import dan-petty/dotfiles into tf/github/dan-petty ([#377](https://github.com/dan-petty/infra/issues/377)) ([619cab6](https://github.com/dan-petty/infra/commit/619cab69fbf8e478a4712e07b395db276ca30c08))


### Bug Fixes

* **k8s:** keep the pause of a service Application ([#375](https://github.com/dan-petty/infra/issues/375)) ([f1881a3](https://github.com/dan-petty/infra/commit/f1881a3f78ea03908ceab2051bae8e63e90e62d8))
* **tf:** stop Renovate from raising required_version ([#376](https://github.com/dan-petty/infra/issues/376)) ([bc53200](https://github.com/dan-petty/infra/commit/bc53200348fd74ea8f309065f1f0a945261f1cbc))

## [0.32.0](https://github.com/dan-petty/infra/compare/v0.31.1...v0.32.0) (2026-12-03)


### Features

* **tf:** add the root tf/github/dan-petty ([#372](https://github.com/dan-petty/infra/issues/372)) ([62ad855](https://github.com/dan-petty/infra/commit/62ad855b8a0128a2b8986d0a6481e83e14233640)), closes [#241](https://github.com/dan-petty/infra/issues/241)

## [0.31.1](https://github.com/dan-petty/infra/compare/v0.31.0...v0.31.1) (2026-12-02)


### Bug Fixes

* **security:** skip the old SBOM file of the Crawl4AI image in Trivy scans ([#357](https://github.com/dan-petty/infra/issues/357)) ([10d486c](https://github.com/dan-petty/infra/commit/10d486c54c2b7c7fe9b34ad690c8fe5c931420ae))
* **tf:** make the GKE nodes private with a Cloud NAT ([#358](https://github.com/dan-petty/infra/issues/358)) ([44e4dbe](https://github.com/dan-petty/infra/commit/44e4dbe101d57f0d307cb51f3c0df0654e45b786))

## [0.31.0](https://github.com/dan-petty/infra/compare/v0.30.5...v0.31.0) (2026-12-02)


### Features

* **helm:** keep the container start series of kube-state-metrics ([#355](https://github.com/dan-petty/infra/issues/355)) ([049b513](https://github.com/dan-petty/infra/commit/049b5130d6054eb093c97e19a16f73ee41a25a64))
* **tf:** add the github-repository module of the repository settings ([#359](https://github.com/dan-petty/infra/issues/359)) ([e6eb3e9](https://github.com/dan-petty/infra/commit/e6eb3e91779e2757f270321dd701d1941a6cc693))


### Bug Fixes

* **ansible:** print the reboot state without a request to reboot ([#362](https://github.com/dan-petty/infra/issues/362)) ([1647db0](https://github.com/dan-petty/infra/commit/1647db0386822a6778cddd47e725391e7f978075)), closes [#228](https://github.com/dan-petty/infra/issues/228)
* **deps:** keep Renovate titles of Docker Hub images in 60 characters ([#364](https://github.com/dan-petty/infra/issues/364)) ([73e9678](https://github.com/dan-petty/infra/commit/73e96783270a63bc983010041cdef1ed9206c692))
* **k8s:** force-update the images of a service ([#366](https://github.com/dan-petty/infra/issues/366)) ([254c858](https://github.com/dan-petty/infra/commit/254c85815801c0664811fa8c0a51146de3263af3))
* **security:** enable the VPC flow and control plane logs of aws-eks ([#354](https://github.com/dan-petty/infra/issues/354)) ([29e91e7](https://github.com/dan-petty/infra/commit/29e91e7fc2dcb9556e6898ba05071c78db0b7171))

## [0.30.5](https://github.com/dan-petty/infra/compare/v0.30.4...v0.30.5) (2026-12-02)


### Bug Fixes

* **tf:** renew the GCP-0057 judgment to 2027-01-02 ([#356](https://github.com/dan-petty/infra/issues/356)) ([5cc1db8](https://github.com/dan-petty/infra/commit/5cc1db875e758f88fef3a1099dee174dd7ee6daa))

## [0.30.4](https://github.com/dan-petty/infra/compare/v0.30.3...v0.30.4) (2026-12-02)


### Bug Fixes

* **deps:** prevent duplicate Renovate PRs for shared tools and copier ([#344](https://github.com/dan-petty/infra/issues/344)) ([3a9d468](https://github.com/dan-petty/infra/commit/3a9d4686e488b15de03389dd035cc523a56b0d96)), closes [#343](https://github.com/dan-petty/infra/issues/343)

## [0.30.3](https://github.com/dan-petty/infra/compare/v0.30.2...v0.30.3) (2026-12-02)


### Bug Fixes

* **helm:** Load rule ConfigMap keys that end in .yaml ([#326](https://github.com/dan-petty/infra/issues/326)) ([42929e9](https://github.com/dan-petty/infra/commit/42929e91b02de87d41f29b121c3311f0b927ecba))

## [0.30.2](https://github.com/dan-petty/infra/compare/v0.30.1...v0.30.2) (2026-12-01)


### Bug Fixes

* **deps:** open an update as soon as it is released ([#322](https://github.com/dan-petty/infra/issues/322)) ([903ccc2](https://github.com/dan-petty/infra/commit/903ccc2c9976ab76953001e5737f7c0cffb9b7bb))
* **deps:** rebase a stale update with the Renovate defaults ([#318](https://github.com/dan-petty/infra/issues/318)) ([64c3e0f](https://github.com/dan-petty/infra/commit/64c3e0f7a3f8bc1cb2cb94ad0f52314a4cb2ee0a)), closes [#306](https://github.com/dan-petty/infra/issues/306)

## [0.30.1](https://github.com/dan-petty/infra/compare/v0.30.0...v0.30.1) (2026-12-01)


### Bug Fixes

* **helm:** reload Prometheus when a rule file changes ([#312](https://github.com/dan-petty/infra/issues/312)) ([548fd6b](https://github.com/dan-petty/infra/commit/548fd6be9a034098740a5133e1bcccccf14a0a77))
* **k8s:** remove the secret path of the browser base ([#313](https://github.com/dan-petty/infra/issues/313)) ([7df541b](https://github.com/dan-petty/infra/commit/7df541b992d948b92961d9df68574801ab6721a4))

## [0.30.0](https://github.com/dan-petty/infra/compare/v0.29.1...v0.30.0) (2026-12-01)


### Features

* **k8s:** add the Playwright browser server base ([#302](https://github.com/dan-petty/infra/issues/302)) ([2c91aec](https://github.com/dan-petty/infra/commit/2c91aec24d3ed1997a433c30abf67d2009243698)), closes [#301](https://github.com/dan-petty/infra/issues/301)

## [0.29.1](https://github.com/dan-petty/infra/compare/v0.29.0...v0.29.1) (2026-12-01)


### Bug Fixes

* **tf:** renew the GCP-0057 judgment to 2026-12-04 ([#293](https://github.com/dan-petty/infra/issues/293)) ([12bc758](https://github.com/dan-petty/infra/commit/12bc758ec08ad667f42dac41bce2f6585a2e8028))

## [0.29.0](https://github.com/dan-petty/infra/compare/v0.28.0...v0.29.0) (2026-11-29)


### Features

* **k8s:** parameterize searxng and crawl4ai bases ([#267](https://github.com/dan-petty/infra/issues/267)) ([36237c1](https://github.com/dan-petty/infra/commit/36237c1c5638d2d386e55c0d5656ec182a27266d))

## [0.28.0](https://github.com/dan-petty/infra/compare/v0.27.1...v0.28.0) (2026-11-29)


### Features

* **k8s:** add searxng and crawl4ai shared bases ([#263](https://github.com/dan-petty/infra/issues/263)) ([d77c71f](https://github.com/dan-petty/infra/commit/d77c71f60b946e946933dbaeee080b39607c0df2)), closes [#262](https://github.com/dan-petty/infra/issues/262)

## [0.27.1](https://github.com/dan-petty/infra/compare/v0.27.0...v0.27.1) (2026-11-28)


### Bug Fixes

* **tf:** renew the GCP-0057 judgment for 3 days ([#253](https://github.com/dan-petty/infra/issues/253)) ([da4b524](https://github.com/dan-petty/infra/commit/da4b524148632eba67070e4e85d6e3b28e33cf24))

## [0.27.0](https://github.com/dan-petty/infra/compare/v0.26.1...v0.27.0) (2026-11-28)


### Features

* call the workflows of github-workflows ([#235](https://github.com/dan-petty/infra/issues/235)) ([f1067fd](https://github.com/dan-petty/infra/commit/f1067fd4675aa75bea5fb30303e63ba7e82b51b1)), closes [#217](https://github.com/dan-petty/infra/issues/217) [#234](https://github.com/dan-petty/infra/issues/234)

## [0.26.1](https://github.com/dan-petty/infra/compare/v0.26.0...v0.26.1) (2026-11-27)


### Bug Fixes

* **helm:** keep the log lines of pods that end in seconds ([#232](https://github.com/dan-petty/infra/issues/232)) ([1815b7b](https://github.com/dan-petty/infra/commit/1815b7b1d1e395d5967ae0640333c12075e49e88))

## [0.26.0](https://github.com/dan-petty/infra/compare/v0.25.3...v0.26.0) (2026-11-27)


### Features

* **templates:** add the OpenSpec folders of openspec init ([#229](https://github.com/dan-petty/infra/issues/229)) ([6656e71](https://github.com/dan-petty/infra/commit/6656e7198925edda1c817b355d37715405cb4ff9))

## [0.25.3](https://github.com/dan-petty/infra/compare/v0.25.2...v0.25.3) (2026-11-27)


### Bug Fixes

* **templates:** give each template file one owner ([#226](https://github.com/dan-petty/infra/issues/226)) ([a8ac12a](https://github.com/dan-petty/infra/commit/a8ac12a191d4de8f5b83270efcb6b66cb89e782b))

## [0.25.2](https://github.com/dan-petty/infra/compare/v0.25.1...v0.25.2) (2026-11-27)


### Bug Fixes

* **deps:** give the copier update of infra its own branch ([#222](https://github.com/dan-petty/infra/issues/222)) ([011160b](https://github.com/dan-petty/infra/commit/011160b75a9659313fc4227a77fb9efe79382cb9)), closes [#216](https://github.com/dan-petty/infra/issues/216)

## [0.25.1](https://github.com/dan-petty/infra/compare/v0.25.0...v0.25.1) (2026-11-27)


### Bug Fixes

* **templates:** pin the infra workflow callers to a commit SHA ([#215](https://github.com/dan-petty/infra/issues/215)) ([b8b8340](https://github.com/dan-petty/infra/commit/b8b8340dbc3e88960b316872a23f7b6bed987b0b))

## [0.25.0](https://github.com/dan-petty/infra/compare/v0.24.3...v0.25.0) (2026-11-27)


### Features

* add a runs-on input to k8s-validate and pr-title ([#209](https://github.com/dan-petty/infra/issues/209)) ([bccb3d8](https://github.com/dan-petty/infra/commit/bccb3d8517ff876be70dc629f46ac9da154e622a))
* **ansible:** set the headless default target in common ([#211](https://github.com/dan-petty/infra/issues/211)) ([98fbb16](https://github.com/dan-petty/infra/commit/98fbb161cab204c825c650575525663c9c2e0083))


### Bug Fixes

* **ansible:** drop k3s pod IPv6 multicast on cni0 with no log ([#212](https://github.com/dan-petty/infra/issues/212)) ([c597c74](https://github.com/dan-petty/infra/commit/c597c747f239793c80f13bef1158a253d0235e23))

## [0.24.3](https://github.com/dan-petty/infra/compare/v0.24.2...v0.24.3) (2026-11-26)


### Bug Fixes

* **ci:** accept the shared title scopes in each repository ([#190](https://github.com/dan-petty/infra/issues/190)) ([849c79e](https://github.com/dan-petty/infra/commit/849c79ed0d86674b1d5d442c60d00d36b1c6a6e0))

## [0.24.2](https://github.com/dan-petty/infra/compare/v0.24.1...v0.24.2) (2026-11-26)


### Bug Fixes

* **ci:** report the required check K8s on every pull request ([#180](https://github.com/dan-petty/infra/issues/180)) ([47e766f](https://github.com/dan-petty/infra/commit/47e766f63ca43135762ba84a35a823dcfb32847f))

## [0.24.1](https://github.com/dan-petty/infra/compare/v0.24.0...v0.24.1) (2026-11-26)


### Bug Fixes

* **tf:** ignore the state and variable files of OpenTofu ([#172](https://github.com/dan-petty/infra/issues/172)) ([74b12b5](https://github.com/dan-petty/infra/commit/74b12b59a51e796236a26cc70eec1582a546c21c)), closes [#171](https://github.com/dan-petty/infra/issues/171)

## [0.24.0](https://github.com/dan-petty/infra/compare/v0.23.1...v0.24.0) (2026-11-26)


### Features

* **argocd:** give a service the values of its environment with patches ([#164](https://github.com/dan-petty/infra/issues/164)) ([be9de8d](https://github.com/dan-petty/infra/commit/be9de8d6bd6c1747d3b5b53135265e909c78e63c))

## [0.23.1](https://github.com/dan-petty/infra/compare/v0.23.0...v0.23.1) (2026-11-26)


### Bug Fixes

* **helm:** leave each backup key Secret to the SeaweedFS operator ([#161](https://github.com/dan-petty/infra/issues/161)) ([c571be7](https://github.com/dan-petty/infra/commit/c571be78f93daeda106337ec14e879e7fb8ac4b4))

## [0.23.0](https://github.com/dan-petty/infra/compare/v0.22.2...v0.23.0) (2026-11-25)


### Features

* turn CPU turbo off or on in the role cpu_tuning ([#156](https://github.com/dan-petty/infra/issues/156)) ([446d0b3](https://github.com/dan-petty/infra/commit/446d0b337a359e1b23429d205593eaf7514cbf2c))

## [0.22.2](https://github.com/dan-petty/infra/compare/v0.22.1...v0.22.2) (2026-11-25)


### Bug Fixes

* split perimeter types and fix the gVisor RuntimeClass ([#152](https://github.com/dan-petty/infra/issues/152)) ([96f0d40](https://github.com/dan-petty/infra/commit/96f0d400e4368305454d7eb70d216b1e9a0de83d))

## [0.22.1](https://github.com/dan-petty/infra/compare/v0.22.0...v0.22.1) (2026-11-25)


### Bug Fixes

* **tf:** renew the GCP-0057 judgment for 3 days ([#150](https://github.com/dan-petty/infra/issues/150)) ([8a34e7e](https://github.com/dan-petty/infra/commit/8a34e7e86478d89757029737392fbb343c192281)), closes [#149](https://github.com/dan-petty/infra/issues/149)

## [0.22.0](https://github.com/dan-petty/infra/compare/v0.21.1...v0.22.0) (2026-11-25)


### Features

* **deps:** request dan-petty on Renovate and release PRs ([#146](https://github.com/dan-petty/infra/issues/146)) ([2656e73](https://github.com/dan-petty/infra/commit/2656e735f3358bf210cedca71b9029bec3d6cfa9)), closes [#145](https://github.com/dan-petty/infra/issues/145)

## [0.21.1](https://github.com/dan-petty/infra/compare/v0.21.0...v0.21.1) (2026-11-24)


### Bug Fixes

* **helm:** split service rule globs in prometheus ([#125](https://github.com/dan-petty/infra/issues/125)) ([#126](https://github.com/dan-petty/infra/issues/126)) ([5785bd3](https://github.com/dan-petty/infra/commit/5785bd3957057586c6a5c6cf463f37cfdc8f01c9))

## [0.21.0](https://github.com/dan-petty/infra/compare/v0.20.1...v0.21.0) (2026-11-24)


### Features

* **deps:** update Renovate abandonment threshold to 18 months ([#123](https://github.com/dan-petty/infra/issues/123)) ([de1907a](https://github.com/dan-petty/infra/commit/de1907a29d453716dd5285601d3188b5efc3b695)), closes [#122](https://github.com/dan-petty/infra/issues/122)

## [0.20.1](https://github.com/dan-petty/infra/compare/v0.20.0...v0.20.1) (2026-11-24)


### Bug Fixes

* **k8s:** allow api server egress in argocd network policy ([#119](https://github.com/dan-petty/infra/issues/119)) ([#120](https://github.com/dan-petty/infra/issues/120)) ([5bbf150](https://github.com/dan-petty/infra/commit/5bbf15047669d2dd37a77e4ba353e5b78f29404b))

## [0.20.0](https://github.com/dan-petty/infra/compare/v0.19.0...v0.20.0) (2026-11-23)


### Features

* **helm:** add the Pyroscope values template ([#97](https://github.com/dan-petty/infra/issues/97)) ([6ed2a0e](https://github.com/dan-petty/infra/commit/6ed2a0eb8bbf5085981f7c1b7cc113a4210880e4)), closes [#90](https://github.com/dan-petty/infra/issues/90)

## [0.19.0](https://github.com/dan-petty/infra/compare/v0.18.0...v0.19.0) (2026-11-23)


### Features

* **helm:** add the Mattermost operator values template ([#95](https://github.com/dan-petty/infra/issues/95)) ([3f8bf39](https://github.com/dan-petty/infra/commit/3f8bf39ce62f618c21bf7f7b11a114c89572a556))

## [0.18.0](https://github.com/dan-petty/infra/compare/v0.17.0...v0.18.0) (2026-11-23)


### Features

* **helm:** add the Grafana values template ([#91](https://github.com/dan-petty/infra/issues/91)) ([da2f6ac](https://github.com/dan-petty/infra/commit/da2f6ac9a67d5920791d737d5f92abfed7a9cfa2)), closes [#76](https://github.com/dan-petty/infra/issues/76)

## [0.17.0](https://github.com/dan-petty/infra/compare/v0.16.0...v0.17.0) (2026-11-23)


### Features

* **helm:** add the Argo CD values templates ([#86](https://github.com/dan-petty/infra/issues/86)) ([40a2159](https://github.com/dan-petty/infra/commit/40a21597863dfbef0decd0ed472e3ba67461b3bc)), closes [#19](https://github.com/dan-petty/infra/issues/19)

## [0.16.0](https://github.com/dan-petty/infra/compare/v0.15.0...v0.16.0) (2026-11-23)


### Features

* **helm:** add the Loki, OTel collector and Tempo values templates ([#83](https://github.com/dan-petty/infra/issues/83)) ([5e9655e](https://github.com/dan-petty/infra/commit/5e9655ef030dc6fb9adc7b67559435feec902e19)), closes [#77](https://github.com/dan-petty/infra/issues/77)

## [0.15.0](https://github.com/dan-petty/infra/compare/v0.14.0...v0.15.0) (2026-11-23)


### Features

* **helm:** add the Prometheus and k8s-monitoring values templates ([#82](https://github.com/dan-petty/infra/issues/82)) ([c679d8d](https://github.com/dan-petty/infra/commit/c679d8d7f3d12f3f9bab220d0b216aad9a1412c2)), closes [#78](https://github.com/dan-petty/infra/issues/78)

## [0.14.0](https://github.com/dan-petty/infra/compare/v0.13.0...v0.14.0) (2026-11-23)


### Features

* **deps:** set Renovate rangeStrategy to bump in base preset ([#80](https://github.com/dan-petty/infra/issues/80)) ([f6c34a3](https://github.com/dan-petty/infra/commit/f6c34a30bd9ef3c70ca94fda4e9c556b961ff371)), closes [#79](https://github.com/dan-petty/infra/issues/79)

## [0.13.0](https://github.com/dan-petty/infra/compare/v0.12.1...v0.13.0) (2026-11-23)


### Features

* **ci:** ask whether the ruleset gates coverage ([#74](https://github.com/dan-petty/infra/issues/74)) ([71ea4ce](https://github.com/dan-petty/infra/commit/71ea4cea1216365a62a457c22171f3d75e22c3bb)), closes [#62](https://github.com/dan-petty/infra/issues/62)

## [0.12.1](https://github.com/dan-petty/infra/compare/v0.12.0...v0.12.1) (2026-11-23)


### Bug Fixes

* **tf:** track the trivy judgments AWS-0104 and GCP-0057 ([#70](https://github.com/dan-petty/infra/issues/70)) ([c1ef612](https://github.com/dan-petty/infra/commit/c1ef612891f74f2890b9975741464cf6f7e97fc0)), closes [#30](https://github.com/dan-petty/infra/issues/30)

## [0.12.0](https://github.com/dan-petty/infra/compare/v0.11.0...v0.12.0) (2026-11-23)


### Features

* **ansible:** add crash-capture and health-check plays ([#68](https://github.com/dan-petty/infra/issues/68)) ([80789dd](https://github.com/dan-petty/infra/commit/80789dd17773d22c004b954d68c281e2778708ef))

## [0.11.0](https://github.com/dan-petty/infra/compare/v0.10.0...v0.11.0) (2026-11-23)


### Features

* **k8s:** add the edge templates ([#66](https://github.com/dan-petty/infra/issues/66)) ([5db70b3](https://github.com/dan-petty/infra/commit/5db70b3af0eafe3b5583c724a7358ec7ca560d2a))

## [0.10.0](https://github.com/dan-petty/infra/compare/v0.9.0...v0.10.0) (2026-11-23)


### Features

* **k8s:** add the perimeter and gVisor RuntimeClass components ([#64](https://github.com/dan-petty/infra/issues/64)) ([8336e90](https://github.com/dan-petty/infra/commit/8336e90e9d2727675d48dbdeb5a731a68c412b34))

## [0.9.0](https://github.com/dan-petty/infra/compare/v0.8.0...v0.9.0) (2026-11-23)


### Features

* **helm:** add the values templates of the platform services ([#61](https://github.com/dan-petty/infra/issues/61)) ([8edcc33](https://github.com/dan-petty/infra/commit/8edcc33548e3b9d2321bbd7e12e836ceca25ff60))

## [0.8.0](https://github.com/dan-petty/infra/compare/v0.7.0...v0.8.0) (2026-11-23)


### Features

* **ci:** automerge release please pull requests ([#58](https://github.com/dan-petty/infra/issues/58)) ([f8736b8](https://github.com/dan-petty/infra/commit/f8736b870b989ee76a2edca5068757cb5414f40e)), closes [#57](https://github.com/dan-petty/infra/issues/57)

## [0.7.0](https://github.com/dan-petty/infra/compare/v0.6.0...v0.7.0) (2026-11-23)


### Features

* **deps:** automerge all Renovate updates ([#54](https://github.com/dan-petty/infra/issues/54)) ([fea4d36](https://github.com/dan-petty/infra/commit/fea4d364aed2aaccbcbfb9be981cc205feeb39fe))

## [0.6.0](https://github.com/dan-petty/infra/compare/v0.5.0...v0.6.0) (2026-11-23)


### Features

* **helm:** give each tenant namespace a backup bucket ([#49](https://github.com/dan-petty/infra/issues/49)) ([32431be](https://github.com/dan-petty/infra/commit/32431beb09eed9aa1abbb714ee579564dc3a9851))

## [0.5.0](https://github.com/dan-petty/infra/compare/v0.4.0...v0.5.0) (2026-11-23)


### Features

* **deps:** automerge lock file maintenance updates ([#50](https://github.com/dan-petty/infra/issues/50)) ([757c660](https://github.com/dan-petty/infra/commit/757c66006c416c777410ceea2e0fe98f37bde800))

## [0.4.0](https://github.com/dan-petty/infra/compare/v0.3.0...v0.4.0) (2026-11-23)


### Features

* **ansible:** ship the common role and the generic plays ([#45](https://github.com/dan-petty/infra/issues/45)) ([18c65c5](https://github.com/dan-petty/infra/commit/18c65c59425698722bc1ec981f4f698af6e8c3c6))

## [0.3.0](https://github.com/dan-petty/infra/compare/v0.2.0...v0.3.0) (2026-11-22)


### Features

* **ci:** add the Copier template of a new repository ([#40](https://github.com/dan-petty/infra/issues/40)) ([3eda7b1](https://github.com/dan-petty/infra/commit/3eda7b17b99a60d6bce24144575577a99bdc9363))

## [0.2.0](https://github.com/dan-petty/infra/compare/v0.1.0...v0.2.0) (2026-11-22)


### Features

* **ci:** add reusable pr-title and release workflows ([#39](https://github.com/dan-petty/infra/issues/39)) ([3ba0c1f](https://github.com/dan-petty/infra/commit/3ba0c1f7fcbdbd677067a475bfe7a21a489fb66e))

## 0.1.0 (2026-11-22)


### Features

* **ansible:** ship the nvidia, gvisor and cpu_tuning roles ([#26](https://github.com/dan-petty/infra/issues/26)) ([9cd9d1f](https://github.com/dan-petty/infra/commit/9cd9d1f3111d590d43f63cbe933f12f63e75c441))
* **argocd:** add the services ApplicationSet base ([#27](https://github.com/dan-petty/infra/issues/27)) ([04bd2f0](https://github.com/dan-petty/infra/commit/04bd2f062cec5df33ce7edd8c6fdcc504c7f437f))
* **ci:** tag each release vX.Y.Z with release-please ([#21](https://github.com/dan-petty/infra/issues/21)) ([ca0f5e2](https://github.com/dan-petty/infra/commit/ca0f5e22639e84f19ee9816eec8fb100b839260e)), closes [#5](https://github.com/dan-petty/infra/issues/5)
* **deps:** host the shared Renovate presets in infra ([#22](https://github.com/dan-petty/infra/issues/22)) ([cb3e1e5](https://github.com/dan-petty/infra/commit/cb3e1e54e17ab0f2f36a588b87c2cb722d850103))
* **k8s:** add a Valkey base for cache and queue stores ([#25](https://github.com/dan-petty/infra/issues/25)) ([6f14e60](https://github.com/dan-petty/infra/commit/6f14e605743112acd1cf815e8f381baccbf7deea))
* **k8s:** add ESO and a secret store for each service ([#31](https://github.com/dan-petty/infra/issues/31)) ([9c71afc](https://github.com/dan-petty/infra/commit/9c71afc0fce104dc89c03f7765e02e00510cc5c8))
* **k8s:** add the service-tenant chart ([#24](https://github.com/dan-petty/infra/issues/24)) ([b367982](https://github.com/dan-petty/infra/commit/b367982868b623500ce256a2df83a60c89f008c4))
* **tf:** add cloud cluster modules on maintained modules ([#29](https://github.com/dan-petty/infra/issues/29)) ([83f7391](https://github.com/dan-petty/infra/commit/83f7391b2249488881063e81cf1b7232ba6b0103))
