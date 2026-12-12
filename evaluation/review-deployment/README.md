# Hosted product-defect gate and native review deployment

Created on12December2026 after the student authorized closing these technical gaps. This is a separate verification branch, not main, and no numbered Release has been published.

- Failure run: https://github.com/JacksonHan33/AIDM7920-HanYushan-MediaDiscovery/actions/runs/48958266140 . The intentionally regressed source compiled, then the existing real reset contract failed with exit132 at the expected assertion. The deployment job was skipped through `needs: product-contract`.
- Restoration run: https://github.com/JacksonHan33/AIDM7920-HanYushan-MediaDiscovery/actions/runs/48958342778 . Restoring the exact original model source made the same hosted contract pass. Deployment state must be read from the final result; it was initially queued.

This is a controlled product-regression demonstration today, not a participant report or a historical accidental bug. Source/test/compiler errors and infrastructure cancellations are not substituted for the failing product assertion. Original shared App source was not modified. The bad commit is retained only as traceable failure evidence on the dedicated branch; its head was restored.

The planned native review environment is an ephemeral Actions iOS simulator. The script builds the actual App, installs, launches, verifies a live process after eight seconds and captures a screenshot. Only a successful execution can establish that deployment. Even then, it is not TestFlight/physical-phone installation, a persistent interactive reviewer URL, or proof of complete user journeys. Whether this native route meets the course's equivalent review-environment requirement remains a grading/approval matter.

Original local RED/GREEN evidence is in ../blocked-defect-current/. Hosted logs are saved here independently of Actions artifact expiry. No Apple signing keys/profiles or participant raw records are uploaded.


## Completed hosted deployment

Run48958342778 completed successfully. Job150581788175 built the real native App, installed and launched it in the hosted iOS simulator, verified it remained alive after8seconds, and saved review-launch.png plus deployment.json. Artifact16611311244 is136879547bytes and expires11January2027; its SHA256 is86d1c4b4ec280f4391c58524904a5e00b30e1e1febb2b5c80509303e49cbe74a. Full job output is retained in simulator-hosted-job.log. This is a genuine ephemeral native simulator deployment and launch smoke check, not a physical-phone distribution, permanent interactive URL or participant journey test.
