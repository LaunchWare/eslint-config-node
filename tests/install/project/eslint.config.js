import { getConfiguration } from "@launchware/eslint-config-node"

const launchware = getConfiguration({ tsconfigRootDir: import.meta.dirname })

export default [...launchware.configs.recommended]
