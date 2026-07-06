workspace "FiberJobSystem"
    configurations { "Debug", "Release" }
    platforms { "x86", "x64", "arm32", "arm64" }
    startproject "FiberJobSystem"

project "FiberJobSystem"
    kind "StaticLib"
    language "C++"
    platforms { "x86", "x64", "arm32", "arm64" }

    includedirs { "src" , "inc"}
    
    cleancommands {
        "{RMDIR} %{prj.location}/lib",
        "{RMDIR} %{prj.location}/obj"
    }

    
    files{
        "./src/**.c",
        "./src/**.cpp"
    }
    -- C files use C17
    filter "files:**.c"
        cdialect "C17"

    -- C++ files use C++20
    filter "files:**.cpp"
        cppdialect "C++20"

    filter { "system:linux", "platforms:x86" }
        removefiles { "src/Windows/**.c"  }
        files { "./src/Linux/X86/**.asm" }
        targetdir "lib/LinuxX86/%{cfg.buildcfg}"
        objdir "obj/LinuxX86/%{cfg.buildcfg}"

    filter { "system:linux", "platforms:x64" }
        removefiles { "src/Windows/**.c"  }
        files { "./src/Linux/X64/**.asm" }
        targetdir "lib/LinuxX64/%{cfg.buildcfg}"
        objdir "obj/LinuxX64/%{cfg.buildcfg}"

    filter { "system:linux", "platforms:arm32" }
        removefiles { "src/Windows/**.c"  }
        files { "./src/Linux/ARM32/**.s" }
        targetdir "lib/LinuxARM32/%{cfg.buildcfg}"
        objdir "obj/LinuxARM32/%{cfg.buildcfg}"

    filter { "system:linux", "platforms:arm64" }
        removefiles { "src/Windows/**.c"  }
        files { "./src/Linux/ARM64/**.s" }
        targetdir "lib/LinuxARM64/%{cfg.buildcfg}"
        objdir "obj/LinuxARM64/%{cfg.buildcfg}"

    filter { "system:windows", "platforms:x86" }
        removefiles { "src/Linux/**.c"  }
        files { "./src/Windows/X86/**.asm" }
        targetdir "lib/WindowsX86/%{cfg.buildcfg}"
        objdir "obj/WindowsX86/%{cfg.buildcfg}"

    filter { "system:windows", "platforms:x64" }
        removefiles { "src/Linux/**.c"  }
        files { "./src/Windows/X64/**.asm" }
        targetdir "lib/WindowsX64/%{cfg.buildcfg}"
        objdir "obj/WindowsX64/%{cfg.buildcfg}"

    filter { "system:windows", "platforms:arm32" }
        removefiles { "src/Linux/**.c"  }
        files { "./src/Windows/ARM32/**.s" }
        targetdir "lib/WindowsARM32/%{cfg.buildcfg}"
        objdir "obj/WindowsARM32/%{cfg.buildcfg}"

    filter { "system:windows", "platforms:arm64" }
        removefiles { "src/Linux/**.c"  }
        files { "./src/Windows/ARM64/**.s" }
        targetdir "lib/WindowsARM64/%{cfg.buildcfg}"
        objdir "obj/WindowsARM64/%{cfg.buildcfg}"
        
        
        -- x86 Linux NASM
    filter { "system:linux", "platforms:x86", "files:**.asm" }
        buildcommands {
            "nasm -f elf32 %{file.relpath} -o %{cfg.objdir}/%{file.basename}.o"
        }
        buildoutputs {
            "%{cfg.objdir}/%{file.basename}.o"
        }


    -- x64 Linux NASM
    filter { "system:linux", "platforms:x64", "files:**.asm" }
        buildcommands {
            "nasm -f elf64 %{file.relpath} -o %{cfg.objdir}/%{file.basename}.o"
        }
        buildoutputs {
            "%{cfg.objdir}/%{file.basename}.o"
        }


    -- Linux ARM32 GNU assembler
    filter { "system:linux", "platforms:arm32", "files:**.s" }
        buildcommands {
            "arm-linux-gnueabihf-as %{file.relpath} -o %{cfg.objdir}/%{file.basename}.o"
        }
        buildoutputs {
            "%{cfg.objdir}/%{file.basename}.o"
        }


    -- Linux ARM64 GNU assembler
    filter { "system:linux", "platforms:arm64", "files:**.s" }
        buildcommands {
            "aarch64-linux-gnu-as %{file.relpath} -o %{cfg.objdir}/%{file.basename}.o"
        }
        buildoutputs {
            "%{cfg.objdir}/%{file.basename}.o"
        }


    -- Windows x86 NASM
    filter { "system:windows", "platforms:x86", "files:**.asm" }
        buildcommands {
            "nasm -f win32 %{file.relpath} -o %{cfg.objdir}/%{file.basename}.obj"
        }
        buildoutputs {
            "%{cfg.objdir}/%{file.basename}.obj"
        }


    -- Windows x64 NASM
    filter { "system:windows", "platforms:x64", "files:**.asm" }
        buildcommands {
            "nasm -f win64 %{file.relpath} -o %{cfg.objdir}/%{file.basename}.obj"
        }
        buildoutputs {
            "%{cfg.objdir}/%{file.basename}.obj"
        }


    -- Windows ARM32
    filter { "system:windows", "platforms:arm32", "files:**.s" }
        buildcommands {
            "armasm %{file.relpath} -o %{cfg.objdir}/%{file.basename}.obj"
        }
        buildoutputs {
            "%{cfg.objdir}/%{file.basename}.obj"
        }


    -- Windows ARM64
    filter { "system:windows", "platforms:arm64", "files:**.s" }
        buildcommands {
            "armasm64 %{file.relpath} -o %{cfg.objdir}/%{file.basename}.obj"
        }
        buildoutputs {
            "%{cfg.objdir}/%{file.basename}.obj"
        }


    filter {}

    filter "configurations:Debug"
        defines { "_DEBUG"  , "DEBUG"}
        symbols "On"

    filter "configurations:Release"
        defines { "NDEBUG" }
        optimize "On"

    filter "platforms:x86"
        architecture "x86"

    filter "platforms:x64"
        architecture "x64"

    filter "platforms:arm32"
        architecture "arm"

    filter "platforms:arm64"
        architecture "arm64"

    

    filter {}
