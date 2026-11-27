#!/usr/bin/env bash
# Exit 1 while ReproducerApp's C++ cannot include a component descriptor header from the react-android prefab, 0 once it builds, 2 when another step fails.
set -u

here="$(cd "$(dirname "$0")" && pwd)"
app="${here}/ReproducerApp"
headers=(
    react/renderer/components/androidswitch/AndroidSwitchComponentDescriptor.h
    react/renderer/components/progressbar/AndroidProgressBarComponentDescriptor.h
    react/renderer/components/safeareaview/SafeAreaViewComponentDescriptor.h
    react/renderer/components/modal/ModalHostViewComponentDescriptor.h
    react/renderer/components/virtualview/VirtualViewComponentDescriptor.h
)

system="$(uname -sm)"
if ! node_version="$(node --version 2>&1)"; then
    echo "step failed: node --version: ${node_version}"
    exit 2
fi
if ! java_version="$(java -version 2>&1)"; then
    echo "step failed: java -version: ${java_version}"
    exit 2
fi
java_version="${java_version//$'\r'/}"
echo "${system}, node ${node_version//$'\r'/}, ${java_version%%$'\n'*}"

if ! install_output="$(cd "${app}" && yarn install --frozen-lockfile --non-interactive 2>&1)"; then
    printf '%s\n' "${install_output}"
    echo "step failed: yarn install"
    exit 2
fi
if ! react_native_version="$(cd "${app}" && node -p 'require("react-native/package.json").version' 2>&1)"; then
    echo "step failed: reading react-native's version: ${react_native_version}"
    exit 2
fi
echo "react-native ${react_native_version}"

echo "== ./gradlew :app:externalNativeBuildDebug -PreactNativeArchitectures=arm64-v8a"
build_output="$(cd "${app}/android" && ./gradlew --no-daemon --console=plain :app:externalNativeBuildDebug -PreactNativeArchitectures=arm64-v8a 2>&1)"
build_status=$?
compiler_lines="$(grep -E "^C/C\+\+: .*ComponentDescriptorProviders\.cpp:[0-9]+:[0-9]+: |^BUILD (SUCCESSFUL|FAILED)" <<<"${build_output}")"
sed -E 's#^C/C\+\+: .*/(ReproducerApp/)#C/C++: \1#' <<<"${compiler_lines}"

missing=()
prefab_include="$(grep -oE -m 1 "[^ ]*/react-android-[^ /]*/prefab/modules/reactnative/include" <<<"${build_output}")"
if [[ -n "${prefab_include}" ]]; then
    echo "== react/renderer/components in ${prefab_include#*/transformed/}"
    ls "${prefab_include}/react/renderer/components"
    echo "== the descriptor headers ComponentDescriptorProviders.cpp includes"
    for header in "${headers[@]}"; do
        if [[ -f "${prefab_include}/${header}" ]]; then
            echo "present: ${header}"
        else
            echo "missing: ${header}"
            missing+=("${header}")
        fi
    done
fi

if [[ "${build_status}" -eq 0 ]]; then
    echo "SUMMARY: every component descriptor header resolves from the react-android prefab"
    exit 0
fi
for header in "${headers[@]}"; do
    if grep -qF "'${header}' file not found" <<<"${build_output}"; then
        if [[ "${#missing[@]}" -eq 0 ]]; then
            missing=("${header}")
        fi
        missing_list="$(printf '%s, ' "${missing[@]}")"
        echo "SUMMARY: the react-android prefab has no ${missing_list%, }"
        exit 1
    fi
done
printf '%s\n' "${build_output}" | tail -n 40
echo "SUMMARY: the build failed for another reason (exit ${build_status})"
exit 2
