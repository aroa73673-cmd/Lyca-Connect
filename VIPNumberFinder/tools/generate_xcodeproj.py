#!/usr/bin/env python3
import hashlib, os

ROOT = os.path.dirname(os.path.abspath(__file__)) + "/.."
APP = "VIPNumberFinder"

def fid(role, path=""):
    return hashlib.md5((role + "|" + path).encode()).hexdigest().upper()[:24]

def file_type(path):
    if path.endswith(".swift"): return "sourcecode.swift"
    if path.endswith(".plist"): return "text.plist.xml"
    if path.endswith(".xcassets"): return "folder.assetcatalog"
    return "text"

app_sources = []
for base, _, files in os.walk(os.path.join(ROOT, APP)):
    for f in sorted(files):
        if f.endswith(".swift"):
            app_sources.append(os.path.relpath(os.path.join(base, f), ROOT))
app_sources.sort()

test_sources = sorted(
    "VIPNumberFinderTests/" + f for f in os.listdir(os.path.join(ROOT, "VIPNumberFinderTests")) if f.endswith(".swift")
)
ui_sources = sorted(
    "VIPNumberFinderUITests/" + f for f in os.listdir(os.path.join(ROOT, "VIPNumberFinderUITests")) if f.endswith(".swift")
)

PRODUCT_APP = fid("product", "app")
PRODUCT_TESTS = fid("product", "tests")
PRODUCT_UITESTS = fid("product", "uitests")
TARGET_APP = fid("target", "app")
TARGET_TESTS = fid("target", "tests")
TARGET_UITESTS = fid("target", "uitests")
PROJECT = fid("project")
MAIN_GROUP = fid("group", "main")
PRODUCTS_GROUP = fid("group", "products")
APP_GROUP = fid("group", "app")
TESTS_GROUP = fid("group", "tests")
UITESTS_GROUP = fid("group", "uitests")
RESOURCES_GROUP = fid("group", "resources")
PROXY_TESTS = fid("proxy", "tests")
PROXY_UITESTS = fid("proxy", "uitests")
DEP_TESTS = fid("dep", "tests")
DEP_UITESTS = fid("dep", "uitests")
PROJ_CONFIG_LIST = fid("configlist", "project")
APP_CONFIG_LIST = fid("configlist", "app")
TESTS_CONFIG_LIST = fid("configlist", "tests")
UITESTS_CONFIG_LIST = fid("configlist", "uitests")
SOURCES_APP = fid("sources", "app")
SOURCES_TESTS = fid("sources", "tests")
SOURCES_UITESTS = fid("sources", "uitests")
FRAMEWORKS_APP = fid("frameworks", "app")
FRAMEWORKS_TESTS = fid("frameworks", "tests")
FRAMEWORKS_UITESTS = fid("frameworks", "uitests")
RES_APP = fid("resources", "app")
RES_TESTS = fid("resources", "tests")
RES_UITESTS = fid("resources", "uitests")
CONFIG_PROJ_DEBUG = fid("config", "project-debug")
CONFIG_PROJ_RELEASE = fid("config", "project-release")
CONFIG_APP_DEBUG = fid("config", "app-debug")
CONFIG_APP_RELEASE = fid("config", "app-release")
CONFIG_TESTS_DEBUG = fid("config", "tests-debug")
CONFIG_TESTS_RELEASE = fid("config", "tests-release")
CONFIG_UITESTS_DEBUG = fid("config", "uitests-debug")
CONFIG_UITESTS_RELEASE = fid("config", "uitests-release")

# group structure
subgroups = {}
for path in app_sources:
    parent = os.path.dirname(path)
    subgroups.setdefault(parent, []).append(path)

def group_id(path):
    return fid("group", path)

def build_id(target, path):
    return fid("build", target + "|" + path)

lines = []
def w(s=""):
    lines.append(s)

w("// !$*UTF8*$!")
w("{")
w("\tarchiveVersion = 1;")
w("\tclasses = {")
w("\t};")
w("\tobjectVersion = 56;")
w("\tobjects = {")
w()
w("/* Begin PBXBuildFile section */")
for path in app_sources:
    w(f"\t\t{build_id('app', path)} /* {os.path.basename(path)} in Sources */ = {{isa = PBXBuildFile; fileRef = {fid('file', path)} /* {os.path.basename(path)} */; }};")
for path in test_sources:
    w(f"\t\t{build_id('tests', path)} /* {os.path.basename(path)} in Sources */ = {{isa = PBXBuildFile; fileRef = {fid('file', path)} /* {os.path.basename(path)} */; }};")
for path in ui_sources:
    w(f"\t\t{build_id('uitests', path)} /* {os.path.basename(path)} in Sources */ = {{isa = PBXBuildFile; fileRef = {fid('file', path)} /* {os.path.basename(path)} */; }};")
assets_path = APP + "/Resources/Assets.xcassets"
w(f"\t\t{build_id('app', assets_path)} /* Assets.xcassets in Resources */ = {{isa = PBXBuildFile; fileRef = {fid('file', assets_path)} /* Assets.xcassets */; }};")
w("/* End PBXBuildFile section */")
w()
w("/* Begin PBXContainerItemProxy section */")
for proxy, target in ((PROXY_TESTS, "tests"), (PROXY_UITESTS, "uitests")):
    w(f"\t\t{proxy} /* PBXContainerItemProxy */ = {{")
    w("\t\t\tisa = PBXContainerItemProxy;")
    w(f"\t\t\tcontainerPortal = {PROJECT} /* Project object */;")
    w("\t\t\tproxyType = 1;")
    w(f"\t\t\tremoteGlobalIDString = {TARGET_APP};")
    w(f"\t\t\tremoteInfo = {APP};")
    w("\t\t};")
w("/* End PBXContainerItemProxy section */")
w()
w("/* Begin PBXFileReference section */")
for path in app_sources + test_sources + ui_sources:
    name = os.path.basename(path)
    w(f"\t\t{fid('file', path)} /* {name} */ = {{isa = PBXFileReference; lastKnownFileType = {file_type(path)}; path = {name}; sourceTree = \"<group>\"; }};")
w(f"\t\t{fid('file', assets_path)} /* Assets.xcassets */ = {{isa = PBXFileReference; lastKnownFileType = folder.assetcatalog; path = Assets.xcassets; sourceTree = \"<group>\"; }};")
w(f"\t\t{fid('file', APP + '/Info.plist')} /* Info.plist */ = {{isa = PBXFileReference; lastKnownFileType = text.plist.xml; path = Info.plist; sourceTree = \"<group>\"; }};")
w(f"\t\t{PRODUCT_APP} /* {APP}.app */ = {{isa = PBXFileReference; explicitFileType = wrapper.application; includeInIndex = 0; path = {APP}.app; sourceTree = BUILT_PRODUCTS_DIR; }};")
w(f"\t\t{PRODUCT_TESTS} /* {APP}Tests.xctest */ = {{isa = PBXFileReference; explicitFileType = wrapper.cfbundle; includeInIndex = 0; path = {APP}Tests.xctest; sourceTree = BUILT_PRODUCTS_DIR; }};")
w(f"\t\t{PRODUCT_UITESTS} /* {APP}UITests.xctest */ = {{isa = PBXFileReference; explicitFileType = wrapper.cfbundle; includeInIndex = 0; path = {APP}UITests.xctest; sourceTree = BUILT_PRODUCTS_DIR; }};")
w("/* End PBXFileReference section */")
w()
w("/* Begin PBXFrameworksBuildPhase section */")
for phase, label in ((FRAMEWORKS_APP, "app"), (FRAMEWORKS_TESTS, "tests"), (FRAMEWORKS_UITESTS, "uitests")):
    w(f"\t\t{phase} /* Frameworks */ = {{")
    w("\t\t\tisa = PBXFrameworksBuildPhase;")
    w("\t\t\tbuildActionMask = 2147483647;")
    w("\t\t\tfiles = (")
    w("\t\t\t);")
    w("\t\t\trunOnlyForDeploymentPostprocessing = 0;")
    w("\t\t};")
w("/* End PBXFrameworksBuildPhase section */")
w()
w("/* Begin PBXGroup section */")
w(f"\t\t{MAIN_GROUP} = {{")
w("\t\t\tisa = PBXGroup;")
w("\t\t\tchildren = (")
w(f"\t\t\t\t{APP_GROUP} /* {APP} */,")
w(f"\t\t\t\t{TESTS_GROUP} /* {APP}Tests */,")
w(f"\t\t\t\t{UITESTS_GROUP} /* {APP}UITests */,")
w(f"\t\t\t\t{PRODUCTS_GROUP} /* Products */,")
w("\t\t\t);")
w("\t\t\tsourceTree = \"<group>\";")
w("\t\t};")

def emit_group(gid, name, path, children):
    w(f"\t\t{gid} /* {name} */ = {{")
    w("\t\t\tisa = PBXGroup;")
    w("\t\t\tchildren = (")
    for child in children:
        w("\t\t\t\t" + child + ",")
    w("\t\t\t);")
    if path is not None:
        w(f"\t\t\tpath = {path};")
    w("\t\t\tsourceTree = \"<group>\";")
    w("\t\t};")

# nested directory groups only (never files)
nested = {}
all_dirs = set()
for path in app_sources:
    parts = path.split("/")[:-1]
    for i in range(1, len(parts)):
        parent = "/".join(parts[:i])
        child_path = "/".join(parts[:i+1])
        nested.setdefault(parent, set()).add(child_path)
        all_dirs.add(child_path)
all_dirs.add(APP + "/Resources")

# app root group children: direct child groups + Info.plist
app_children = []
for d in sorted(all_dirs):
    if os.path.dirname(d) == APP:
        app_children.append(f"{group_id(d)} /* {os.path.basename(d)} */")
app_children.append(f"{fid('file', APP + '/Info.plist')} /* Info.plist */")
emit_group(APP_GROUP, APP, APP, app_children)

for d in sorted(all_dirs):
    name = os.path.basename(d)
    dir_children = []
    for sub in sorted(nested.get(d, [])):
        dir_children.append(f"{group_id(sub)} /* {os.path.basename(sub)} */")
    for path in app_sources:
        if os.path.dirname(path) == d:
            dir_children.append(f"{fid('file', path)} /* {os.path.basename(path)} */")
    if d == APP + "/Resources":
        dir_children.append(f"{fid('file', assets_path)} /* Assets.xcassets */")
    emit_group(group_id(d), name, name, dir_children)

emit_group(TESTS_GROUP, APP + "Tests", APP + "Tests",
           [f"{fid('file', p)} /* {os.path.basename(p)} */" for p in test_sources])
emit_group(UITESTS_GROUP, APP + "UITests", APP + "UITests",
           [f"{fid('file', p)} /* {os.path.basename(p)} */" for p in ui_sources])
emit_group(PRODUCTS_GROUP, "Products", None,
           [f"{PRODUCT_APP} /* {APP}.app */",
            f"{PRODUCT_TESTS} /* {APP}Tests.xctest */",
            f"{PRODUCT_UITESTS} /* {APP}UITests.xctest */"])
w("/* End PBXGroup section */")
w()
w("/* Begin PBXNativeTarget section */")
w(f"\t\t{TARGET_APP} /* {APP} */ = {{")
w("\t\t\tisa = PBXNativeTarget;")
w(f"\t\t\tbuildConfigurationList = {APP_CONFIG_LIST} /* Build configuration list for PBXNativeTarget \"{APP}\" */;")
w("\t\t\tbuildPhases = (")
w(f"\t\t\t\t{SOURCES_APP} /* Sources */,")
w(f"\t\t\t\t{FRAMEWORKS_APP} /* Frameworks */,")
w(f"\t\t\t\t{RES_APP} /* Resources */,")
w("\t\t\t);")
w("\t\t\tbuildRules = (")
w("\t\t\t);")
w("\t\t\tdependencies = (")
w("\t\t\t);")
w(f"\t\t\tname = {APP};")
w(f"\t\t\tproductName = {APP};")
w(f"\t\t\tproductReference = {PRODUCT_APP} /* {APP}.app */;")
w("\t\t\tproductType = \"com.apple.product-type.application\";")
w("\t\t};")
w(f"\t\t{TARGET_TESTS} /* {APP}Tests */ = {{")
w("\t\t\tisa = PBXNativeTarget;")
w(f"\t\t\tbuildConfigurationList = {TESTS_CONFIG_LIST} /* Build configuration list for PBXNativeTarget \"{APP}Tests\" */;")
w("\t\t\tbuildPhases = (")
w(f"\t\t\t\t{SOURCES_TESTS} /* Sources */,")
w(f"\t\t\t\t{FRAMEWORKS_TESTS} /* Frameworks */,")
w(f"\t\t\t\t{RES_TESTS} /* Resources */,")
w("\t\t\t);")
w("\t\t\tbuildRules = (")
w("\t\t\t);")
w("\t\t\tdependencies = (")
w(f"\t\t\t\t{DEP_TESTS} /* PBXTargetDependency */,")
w("\t\t\t);")
w(f"\t\t\tname = {APP}Tests;")
w(f"\t\t\tproductName = {APP}Tests;")
w(f"\t\t\tproductReference = {PRODUCT_TESTS} /* {APP}Tests.xctest */;")
w("\t\t\tproductType = \"com.apple.product-type.bundle.unit-test\";")
w("\t\t};")
w(f"\t\t{TARGET_UITESTS} /* {APP}UITests */ = {{")
w("\t\t\tisa = PBXNativeTarget;")
w(f"\t\t\tbuildConfigurationList = {UITESTS_CONFIG_LIST} /* Build configuration list for PBXNativeTarget \"{APP}UITests\" */;")
w("\t\t\tbuildPhases = (")
w(f"\t\t\t\t{SOURCES_UITESTS} /* Sources */,")
w(f"\t\t\t\t{FRAMEWORKS_UITESTS} /* Frameworks */,")
w(f"\t\t\t\t{RES_UITESTS} /* Resources */,")
w("\t\t\t);")
w("\t\t\tbuildRules = (")
w("\t\t\t);")
w("\t\t\tdependencies = (")
w(f"\t\t\t\t{DEP_UITESTS} /* PBXTargetDependency */,")
w("\t\t\t);")
w(f"\t\t\tname = {APP}UITests;")
w(f"\t\t\tproductName = {APP}UITests;")
w(f"\t\t\tproductReference = {PRODUCT_UITESTS} /* {APP}UITests.xctest */;")
w("\t\t\tproductType = \"com.apple.product-type.bundle.ui-testing\";")
w("\t\t};")
w("/* End PBXNativeTarget section */")
w()
w("/* Begin PBXProject section */")
w(f"\t\t{PROJECT} /* Project object */ = {{")
w("\t\t\tisa = PBXProject;")
w("\t\t\tattributes = {")
w("\t\t\t\tBuildIndependentTargetsInParallel = 1;")
w("\t\t\t\tLastSwiftUpdateCheck = 1600;")
w("\t\t\t\tLastUpgradeCheck = 1600;")
w("\t\t\t\tTargetAttributes = {")
w(f"\t\t\t\t\t{TARGET_APP} = {{")
w("\t\t\t\t\t\tCreatedOnToolsVersion = 16.0;")
w("\t\t\t\t\t};")
w(f"\t\t\t\t\t{TARGET_TESTS} = {{")
w("\t\t\t\t\t\tCreatedOnToolsVersion = 16.0;")
w(f"\t\t\t\t\t\tTestTargetID = {TARGET_APP};")
w("\t\t\t\t\t};")
w(f"\t\t\t\t\t{TARGET_UITESTS} = {{")
w("\t\t\t\t\t\tCreatedOnToolsVersion = 16.0;")
w(f"\t\t\t\t\t\tTestTargetID = {TARGET_APP};")
w("\t\t\t\t\t};")
w("\t\t\t\t};")
w("\t\t\t};")
w(f"\t\t\tbuildConfigurationList = {PROJ_CONFIG_LIST} /* Build configuration list for PBXProject \"{APP}\" */;")
w("\t\t\tcompatibilityVersion = \"Xcode 14.0\";")
w("\t\t\tdevelopmentRegion = en;")
w("\t\t\thasScannedForEncodings = 0;")
w("\t\t\tknownRegions = (")
w("\t\t\t\ten,")
w("\t\t\t\tBase,")
w("\t\t\t);")
w(f"\t\t\tmainGroup = {MAIN_GROUP};")
w(f"\t\t\tproductRefGroup = {PRODUCTS_GROUP} /* Products */;")
w("\t\t\tprojectDirPath = \"\";")
w("\t\t\tprojectRoot = \"\";")
w("\t\t\ttargets = (")
w(f"\t\t\t\t{TARGET_APP} /* {APP} */,")
w(f"\t\t\t\t{TARGET_TESTS} /* {APP}Tests */,")
w(f"\t\t\t\t{TARGET_UITESTS} /* {APP}UITests */,")
w("\t\t\t);")
w("\t\t};")
w("/* End PBXProject section */")
w()
w("/* Begin PBXResourcesBuildPhase section */")
for phase in (RES_APP, RES_TESTS, RES_UITESTS):
    w(f"\t\t{phase} /* Resources */ = {{")
    w("\t\t\tisa = PBXResourcesBuildPhase;")
    w("\t\t\tbuildActionMask = 2147483647;")
    w("\t\t\tfiles = (")
    if phase == RES_APP:
        w(f"\t\t\t\t{build_id('app', assets_path)} /* Assets.xcassets in Resources */,")
    w("\t\t\t);")
    w("\t\t\trunOnlyForDeploymentPostprocessing = 0;")
    w("\t\t};")
w("/* End PBXResourcesBuildPhase section */")
w()
w("/* Begin PBXSourcesBuildPhase section */")
w(f"\t\t{SOURCES_APP} /* Sources */ = {{")
w("\t\t\tisa = PBXSourcesBuildPhase;")
w("\t\t\tbuildActionMask = 2147483647;")
w("\t\t\tfiles = (")
for path in app_sources:
    w(f"\t\t\t\t{build_id('app', path)} /* {os.path.basename(path)} in Sources */,")
w("\t\t\t);")
w("\t\t\trunOnlyForDeploymentPostprocessing = 0;")
w("\t\t};")
w(f"\t\t{SOURCES_TESTS} /* Sources */ = {{")
w("\t\t\tisa = PBXSourcesBuildPhase;")
w("\t\t\tbuildActionMask = 2147483647;")
w("\t\t\tfiles = (")
for path in test_sources:
    w(f"\t\t\t\t{build_id('tests', path)} /* {os.path.basename(path)} in Sources */,")
w("\t\t\t);")
w("\t\t\trunOnlyForDeploymentPostprocessing = 0;")
w("\t\t};")
w(f"\t\t{SOURCES_UITESTS} /* Sources */ = {{")
w("\t\t\tisa = PBXSourcesBuildPhase;")
w("\t\t\tbuildActionMask = 2147483647;")
w("\t\t\tfiles = (")
for path in ui_sources:
    w(f"\t\t\t\t{build_id('uitests', path)} /* {os.path.basename(path)} in Sources */,")
w("\t\t\t);")
w("\t\t\trunOnlyForDeploymentPostprocessing = 0;")
w("\t\t};")
w("/* End PBXSourcesBuildPhase section */")
w()
w("/* Begin PBXTargetDependency section */")
for dep, proxy in ((DEP_TESTS, PROXY_TESTS), (DEP_UITESTS, PROXY_UITESTS)):
    w(f"\t\t{dep} /* PBXTargetDependency */ = {{")
    w("\t\t\tisa = PBXTargetDependency;")
    w(f"\t\t\ttarget = {TARGET_APP} /* {APP} */;")
    w(f"\t\t\ttargetProxy = {proxy} /* PBXContainerItemProxy */;")
    w("\t\t};")
w("/* End PBXTargetDependency section */")
w()

project_common = {
    "ALWAYS_SEARCH_USER_PATHS": "NO",
    "ASSETCATALOG_COMPILER_GENERATE_SWIFT_ASSET_SYMBOL_EXTENSIONS": "YES",
    "CLANG_ANALYZER_NONNULL": "YES",
    "CLANG_ANALYZER_NUMBER_OBJECT_CONVERSION": "YES_AGGRESSIVE",
    "CLANG_CXX_LANGUAGE_STANDARD": '"gnu++20"',
    "CLANG_ENABLE_MODULES": "YES",
    "CLANG_ENABLE_OBJC_ARC": "YES",
    "CLANG_ENABLE_OBJC_WEAK": "YES",
    "CLANG_WARN_BLOCK_CAPTURE_AUTORELEASING": "YES",
    "CLANG_WARN_BOOL_CONVERSION": "YES",
    "CLANG_WARN_COMMA": "YES",
    "CLANG_WARN_CONSTANT_CONVERSION": "YES",
    "CLANG_WARN_DEPRECATED_OBJC_IMPLEMENTATIONS": "YES",
    "CLANG_WARN_DIRECT_OBJC_ISA_USAGE": "YES_ERROR",
    "CLANG_WARN_DOCUMENTATION_COMMENTS": "YES",
    "CLANG_WARN_EMPTY_BODY": "YES",
    "CLANG_WARN_ENUM_CONVERSION": "YES",
    "CLANG_WARN_INFINITE_RECURSION": "YES",
    "CLANG_WARN_INT_CONVERSION": "YES",
    "CLANG_WARN_NON_LITERAL_NULL_CONVERSION": "YES",
    "CLANG_WARN_OBJC_IMPLICIT_RETAIN_SELF": "YES",
    "CLANG_WARN_OBJC_LITERAL_CONVERSION": "YES",
    "CLANG_WARN_OBJC_ROOT_CLASS": "YES_ERROR",
    "CLANG_WARN_QUOTED_INCLUDE_IN_FRAMEWORK_HEADER": "YES",
    "CLANG_WARN_RANGE_LOOP_ANALYSIS": "YES",
    "CLANG_WARN_STRICT_PROTOTYPES": "YES",
    "CLANG_WARN_SUSPICIOUS_MOVE": "YES",
    "CLANG_WARN_UNGUARDED_AVAILABILITY": "YES_AGGRESSIVE",
    "CLANG_WARN_UNREACHABLE_CODE": "YES",
    "CLANG_WARN__DUPLICATE_METHOD_MATCH": "YES",
    "COPY_PHASE_STRIP": "NO",
    "ENABLE_STRICT_OBJC_MSGSEND": "YES",
    "ENABLE_USER_SCRIPT_SANDBOXING": "YES",
    "GCC_C_LANGUAGE_STANDARD": "gnu17",
    "GCC_NO_COMMON_BLOCKS": "YES",
    "GCC_WARN_64_TO_32_BIT_CONVERSION": "YES",
    "GCC_WARN_ABOUT_RETURN_TYPE": "YES_ERROR",
    "GCC_WARN_UNDECLARED_SELECTOR": "YES",
    "GCC_WARN_UNINITIALIZED_AUTOS": "YES_AGGRESSIVE",
    "GCC_WARN_UNUSED_FUNCTION": "YES",
    "GCC_WARN_UNUSED_VARIABLE": "YES",
    "IPHONEOS_DEPLOYMENT_TARGET": "17.0",
    "LOCALIZATION_PREFERS_STRING_CATALOGS": "YES",
    "MTL_FAST_MATH": "YES",
    "SDKROOT": "iphoneos",
    "SWIFT_VERSION": "6.0",
}

def emit_config(cid, name, settings):
    w(f"\t\t{cid} /* {name} */ = {{")
    w("\t\t\tisa = XCBuildConfiguration;")
    w("\t\t\tbuildSettings = {")
    for key in sorted(settings):
        w(f"\t\t\t\t{key} = {settings[key]};")
    w("\t\t\t};")
    w(f"\t\t\tname = {name};")
    w("\t\t};")

w("/* Begin XCBuildConfiguration section */")
debug_common = dict(project_common)
debug_common.update({
    "DEBUG_INFORMATION_FORMAT": "dwarf",
    "ENABLE_TESTABILITY": "YES",
    "GCC_DYNAMIC_NO_PIC": "NO",
    "GCC_OPTIMIZATION_LEVEL": "0",
    "GCC_PREPROCESSOR_DEFINITIONS": '("DEBUG=1", "$(inherited)")',
    "MTL_ENABLE_DEBUG_INFO": "INCLUDE_SOURCE",
    "ONLY_ACTIVE_ARCH": "YES",
    "SWIFT_ACTIVE_COMPILATION_CONDITIONS": '"DEBUG $(inherited)"',
    "SWIFT_OPTIMIZATION_LEVEL": '"-Onone"',
})
release_common = dict(project_common)
release_common.update({
    "DEBUG_INFORMATION_FORMAT": '"dwarf-with-dsym"',
    "ENABLE_NS_ASSERTIONS": "NO",
    "MTL_ENABLE_DEBUG_INFO": "NO",
    "SWIFT_COMPILATION_MODE": "wholemodule",
    "VALIDATE_PRODUCT": "YES",
})
emit_config(CONFIG_PROJ_DEBUG, "Debug", debug_common)
emit_config(CONFIG_PROJ_RELEASE, "Release", release_common)

app_settings = {
    "ASSETCATALOG_COMPILER_APPICON_NAME": "AppIcon",
    "ASSETCATALOG_COMPILER_GLOBAL_ACCENT_COLOR_NAME": "AccentColor",
    "CODE_SIGN_STYLE": "Automatic",
    "CURRENT_PROJECT_VERSION": "1",
    "ENABLE_PREVIEWS": "YES",
    "GENERATE_INFOPLIST_FILE": "NO",
    "INFOPLIST_FILE": APP + "/Info.plist",
    "IPHONEOS_DEPLOYMENT_TARGET": "17.0",
    "LD_RUNPATH_SEARCH_PATHS": '("$(inherited)", "@executable_path/Frameworks")',
    "MARKETING_VERSION": "1.0.0",
    "PRODUCT_BUNDLE_IDENTIFIER": "com.aroa73673.vipnumberfinder",
    "PRODUCT_NAME": '"$(TARGET_NAME)"',
    "SUPPORTED_PLATFORMS": '"iphoneos iphonesimulator"',
    "SUPPORTS_MACCATALYST": "NO",
    "SWIFT_EMIT_LOC_STRINGS": "YES",
    "SWIFT_VERSION": "6.0",
    "TARGETED_DEVICE_FAMILY": '"1,2"',
}
emit_config(CONFIG_APP_DEBUG, "Debug", app_settings)
emit_config(CONFIG_APP_RELEASE, "Release", app_settings)

tests_settings = {
    "BUNDLE_LOADER": '"$(TEST_HOST)"',
    "CODE_SIGN_STYLE": "Automatic",
    "CURRENT_PROJECT_VERSION": "1",
    "GENERATE_INFOPLIST_FILE": "YES",
    "IPHONEOS_DEPLOYMENT_TARGET": "17.0",
    "MARKETING_VERSION": "1.0.0",
    "PRODUCT_BUNDLE_IDENTIFIER": "com.aroa73673.vipnumberfinder.tests",
    "PRODUCT_NAME": '"$(TARGET_NAME)"',
    "SWIFT_VERSION": "6.0",
    "TARGETED_DEVICE_FAMILY": '"1,2"',
    "TEST_HOST": f'"$(BUILT_PRODUCTS_DIR)/{APP}.app/$(BUNDLE_EXECUTABLE_FOLDER_PATH)/{APP}"',
}
emit_config(CONFIG_TESTS_DEBUG, "Debug", tests_settings)
emit_config(CONFIG_TESTS_RELEASE, "Release", tests_settings)

ui_settings = {
    "CODE_SIGN_STYLE": "Automatic",
    "CURRENT_PROJECT_VERSION": "1",
    "GENERATE_INFOPLIST_FILE": "YES",
    "IPHONEOS_DEPLOYMENT_TARGET": "17.0",
    "MARKETING_VERSION": "1.0.0",
    "PRODUCT_BUNDLE_IDENTIFIER": "com.aroa73673.vipnumberfinder.uitests",
    "PRODUCT_NAME": '"$(TARGET_NAME)"',
    "SWIFT_VERSION": "6.0",
    "TARGETED_DEVICE_FAMILY": '"1,2"',
    "TEST_TARGET_NAME": APP,
}
emit_config(CONFIG_UITESTS_DEBUG, "Debug", ui_settings)
emit_config(CONFIG_UITESTS_RELEASE, "Release", ui_settings)
w("/* End XCBuildConfiguration section */")
w()
w("/* Begin XCConfigurationList section */")
for cid, label, debug, release in (
    (PROJ_CONFIG_LIST, "PBXProject", CONFIG_PROJ_DEBUG, CONFIG_PROJ_RELEASE),
    (APP_CONFIG_LIST, f'PBXNativeTarget "{APP}"', CONFIG_APP_DEBUG, CONFIG_APP_RELEASE),
    (TESTS_CONFIG_LIST, f'PBXNativeTarget "{APP}Tests"', CONFIG_TESTS_DEBUG, CONFIG_TESTS_RELEASE),
    (UITESTS_CONFIG_LIST, f'PBXNativeTarget "{APP}UITests"', CONFIG_UITESTS_DEBUG, CONFIG_UITESTS_RELEASE),
):
    w(f"\t\t{cid} /* Build configuration list for {label} */ = {{")
    w("\t\t\tisa = XCConfigurationList;")
    w("\t\t\tbuildConfigurations = (")
    w(f"\t\t\t\t{debug} /* Debug */,")
    w(f"\t\t\t\t{release} /* Release */,")
    w("\t\t\t);")
    w("\t\t\tdefaultConfigurationIsVisible = 0;")
    w("\t\t\tdefaultConfigurationName = Release;")
    w("\t\t};")
w("/* End XCConfigurationList section */")
w("\t};")
w(f"\trootObject = {PROJECT} /* Project object */;")
w("}")

open(os.path.join(ROOT, APP + ".xcodeproj", "project.pbxproj"), "w").write("\n".join(lines) + "\n")

scheme = f'''<?xml version="1.0" encoding="UTF-8"?>
<Scheme LastUpgradeVersion = "1600" version = "1.7">
   <BuildAction parallelizeBuildables = "YES" buildImplicitDependencies = "YES">
      <BuildActionEntries>
         <BuildActionEntry buildForTesting = "YES" buildForRunning = "YES" buildForProfiling = "YES" buildForArchiving = "YES" buildForAnalyzing = "YES">
            <BuildableReference BuildableIdentifier = "primary" BlueprintIdentifier = "{TARGET_APP}" BuildableName = "{APP}.app" BlueprintName = "{APP}" ReferencedContainer = "container:{APP}.xcodeproj">
            </BuildableReference>
         </BuildActionEntry>
         <BuildActionEntry buildForTesting = "YES" buildForRunning = "NO" buildForProfiling = "NO" buildForArchiving = "NO" buildForAnalyzing = "NO">
            <BuildableReference BuildableIdentifier = "primary" BlueprintIdentifier = "{TARGET_TESTS}" BuildableName = "{APP}Tests.xctest" BlueprintName = "{APP}Tests" ReferencedContainer = "container:{APP}.xcodeproj">
            </BuildableReference>
         </BuildActionEntry>
         <BuildActionEntry buildForTesting = "YES" buildForRunning = "NO" buildForProfiling = "NO" buildForArchiving = "NO" buildForAnalyzing = "NO">
            <BuildableReference BuildableIdentifier = "primary" BlueprintIdentifier = "{TARGET_UITESTS}" BuildableName = "{APP}UITests.xctest" BlueprintName = "{APP}UITests" ReferencedContainer = "container:{APP}.xcodeproj">
            </BuildableReference>
         </BuildActionEntry>
      </BuildActionEntries>
   </BuildAction>
   <TestAction buildConfiguration = "Debug" selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.Debugger.LLDB" selectedLauncherIdentifier = "Xcode.DebuggerFoundation.Launcher.LLDB" shouldUseLaunchSchemeArgsEnv = "YES">
      <Testables>
         <TestableReference skipped = "NO">
            <BuildableReference BuildableIdentifier = "primary" BlueprintIdentifier = "{TARGET_TESTS}" BuildableName = "{APP}Tests.xctest" BlueprintName = "{APP}Tests" ReferencedContainer = "container:{APP}.xcodeproj">
            </BuildableReference>
         </TestableReference>
         <TestableReference skipped = "NO">
            <BuildableReference BuildableIdentifier = "primary" BlueprintIdentifier = "{TARGET_UITESTS}" BuildableName = "{APP}UITests.xctest" BlueprintName = "{APP}UITests" ReferencedContainer = "container:{APP}.xcodeproj">
            </BuildableReference>
         </TestableReference>
      </Testables>
   </TestAction>
   <LaunchAction buildConfiguration = "Debug" selectedDebuggerIdentifier = "Xcode.DebuggerFoundation.Debugger.LLDB" selectedLauncherIdentifier = "Xcode.DebuggerFoundation.Launcher.LLDB" launchStyle = "0" useCustomWorkingDirectory = "NO" ignoresPersistentStateOnLaunch = "NO" debugDocumentVersioning = "YES" debugServiceExtension = "internal" allowLocationSimulation = "YES">
      <BuildableProductRunnable runnableDebuggingMode = "0">
         <BuildableReference BuildableIdentifier = "primary" BlueprintIdentifier = "{TARGET_APP}" BuildableName = "{APP}.app" BlueprintName = "{APP}" ReferencedContainer = "container:{APP}.xcodeproj">
         </BuildableReference>
      </BuildableProductRunnable>
   </LaunchAction>
   <ProfileAction buildConfiguration = "Release" shouldUseLaunchSchemeArgsEnv = "YES" savedToolIdentifier = "" useCustomWorkingDirectory = "NO" debugDocumentVersioning = "YES">
      <BuildableProductRunnable runnableDebuggingMode = "0">
         <BuildableReference BuildableIdentifier = "primary" BlueprintIdentifier = "{TARGET_APP}" BuildableName = "{APP}.app" BlueprintName = "{APP}" ReferencedContainer = "container:{APP}.xcodeproj">
         </BuildableReference>
      </BuildableProductRunnable>
   </ProfileAction>
   <AnalyzeAction buildConfiguration = "Debug">
   </AnalyzeAction>
   <ArchiveAction buildConfiguration = "Release" revealArchiveInOrganizer = "YES">
   </ArchiveAction>
</Scheme>
'''
open(os.path.join(ROOT, APP + ".xcodeproj", "xcshareddata", "xcschemes", APP + ".xcscheme"), "w").write(scheme)
print("Generated project with", len(app_sources), "app sources,", len(test_sources), "unit tests,", len(ui_sources), "UI tests")
