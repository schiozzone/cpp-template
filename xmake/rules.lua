rule("template")
	on_config(function (target)
		import("lib.detect.find_program")
		local is_cl = target:has_tool("cxx", "cl", "clang_cl")
		local is_gcc = target:has_tool("cxx", "gcc", "gxx")
		local is_clang = target:has_tool("cxx", "clang", "clangxx")

		if is_cl then
			target:add("cxxflags", "/W4", "/permissive-", "/Zc:__cplusplus")
			if has_config("werror") then target:add("cxxflags", "/WX") end
		else
			target:add("cxxflags", "-Wall", "-Wextra", "-Wpedantic", "-Wshadow", "-Wconversion", "-Wsign-conversion",
				"-Wold-style-cast", "-Wnon-virtual-dtor", "-Woverloaded-virtual", "-Wcast-align",
				"-Wnull-dereference", "-Wdouble-promotion", "-Wformat=2", "-Wimplicit-fallthrough")
			if is_gcc then
				target:add("cxxflags", "-Wduplicated-cond", "-Wduplicated-branches", "-Wlogical-op", "-Wuseless-cast")
			end
			if has_config("werror") then target:add("cxxflags", "-Werror") end
		end

		-- /MD links the runtime dynamically, /MT links it statically
		if is_plat("windows") then
			target:set("runtimes", is_mode("debug") and "MDd" or "MT")
		end

		local linking = target:is_binary() or target:is_shared()
		if not linking then return end
		local ldkind = target:is_shared() and "shflags" or "ldflags"

		local linker = get_config("linker") or "auto"
		if linker == "auto" then
			if has_config("llvm") then linker = "lld"
			elseif is_plat("linux") and find_program("mold") then linker = "mold"
			else linker = "system" end
		end
		if linker == "mold" or linker == "lld" then
			if not is_cl then target:add(ldkind, "-fuse-ld=" .. linker) end
		elseif linker == "wild" then
			local wild = find_program("wild")
			if not wild then raise("linker: wild is not installed") end
			if is_clang then
				target:add(ldkind, "--ld-path=" .. wild)
			else
				-- Workaround for GCC
				local dir = path.join(os.projectdir(), "build", ".wild")
				os.mkdir(dir)
				os.ln(wild, path.join(dir, "ld"), {force = true})
				target:add(ldkind, "-B" .. dir)
			end
		end

		if not target:is_binary() or is_mode("debug") then return end

		if is_plat("linux") then
			target:add("ldflags", "-static-libstdc++", "-static-libgcc")
		elseif is_plat("mingw") then
			target:add("ldflags", "-static")
		end
	end)
rule_end()
