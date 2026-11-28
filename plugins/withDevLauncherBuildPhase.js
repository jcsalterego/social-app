const {withXcodeProject} = require('expo/config-plugins')

const BUILD_PHASE_NAME =
  '"[Expo Dev Launcher] Strip Local Network Keys for Release"'

module.exports = function withDevLauncherBuildPhase(config) {
  return withXcodeProject(config, config => {
    const buildPhases =
      config.modResults.hash.project.objects.PBXShellScriptBuildPhase
    const buildPhase = Object.values(buildPhases).find(
      phase => phase.name === BUILD_PHASE_NAME,
    )

    if (buildPhase) {
      buildPhase.alwaysOutOfDate = 1
      buildPhase.outputPaths = []
    }

    return config
  })
}
