set_project("cpp-template")

-- SETTINGS

includes("xmake/options.lua", "xmake/rules.lua", "xmake/tasks.lua")

set_languages("c++23")
add_rules("mode.debug", "mode.release", "mode.releasedbg")
add_rules("template")
add_rules("plugin.compile_commands.autoupdate", {outputdir = "build", lsp = "clangd"})

if has_config("llvm") then
	set_toolchains(is_plat("windows") and "clang-cl" or "clang")
end

local sanitizer = get_config("sanitizer") or "none"

-- /MD links the runtime dynamically, /MT links it statically
-- clang-cl's sanitizer runtimes are only built against /MD
if is_plat("windows") then
	set_runtimes(sanitizer ~= "none" and "MD" or is_mode("debug") and "MDd" or "MT")
end

if has_config("tests") then
	add_requires("catch2", {configs = {asan = sanitizer:find("address", 1, true) ~= nil}})
end

-- TARGETS

target("cpp-template")
	set_kind("static")
	add_files("src/**.cpp")
	add_includedirs("include", {public = true})
	add_includedirs("src")
	add_headerfiles("include/(cpp-template/*.hpp)")

-- separating domain logic (src/) from the presentation
if has_config("entry") then
	target("cpp-template-cli")
		set_kind("binary")
		add_files("entry/*.cpp")
		add_deps("cpp-template")
end

if has_config("tests") then
	target("cpp-template-tests")
		set_kind("binary")
		set_default(false)
		add_files("tests/**.cpp")
		add_includedirs("src")
		add_deps("cpp-template")
		add_packages("catch2")
		add_tests("default")
end