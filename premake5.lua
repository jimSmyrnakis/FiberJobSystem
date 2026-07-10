workspace "Engine"
    configurations { "Debug", "Release" , "Dist" }
    platforms { "x86", "x64", "arm32", "arm64" }
    
    startproject "FiberJobSystem"

    filter "platforms:x86"
        architecture "x86"

    filter "platforms:x64"
        architecture "x64"

    filter "platforms:arm32"
        architecture "arm"

    filter "platforms:arm64"
        architecture "arm64"
    
    filter{}

project "FiberJobSystem"
    kind "StaticLib"
    language "C++"
    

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

    filter{}







    filter { "system:linux", "platforms:x86" }
        removefiles { "src/Windows/**"   }
        files{"src/Linux/x86/*.asm"}
        targetdir "lib/LinuxX86/%{cfg.buildcfg}"
        objdir "obj/LinuxX86/%{cfg.buildcfg}"

    filter { "system:linux", "platforms:x64" }
        removefiles { "src/Windows/**"   }
        files{"src/Linux/x64/*.asm"}
        targetdir "lib/LinuxX64/%{cfg.buildcfg}"
        objdir "obj/LinuxX64/%{cfg.buildcfg}"

    filter { "system:linux", "platforms:arm32" }
        removefiles { "src/Windows/**"   }
        files{"src/Linux/ARM32/*.s"}
        targetdir "lib/LinuxARM32/%{cfg.buildcfg}"
        objdir "obj/LinuxARM32/%{cfg.buildcfg}"

    filter { "system:linux", "platforms:arm64" }
        removefiles { "src/Windows/**"   }
        files{"src/Linux/ARM64/*.s"}
        targetdir "lib/LinuxARM64/%{cfg.buildcfg}"
        objdir "obj/LinuxARM64/%{cfg.buildcfg}"

    filter{}






    filter { "system:windows", "platforms:x86" }
        removefiles { "src/Linux/**"   }
        files{"src/Windows/x86/*.asm"}
        targetdir "lib/WindowsX86/%{cfg.buildcfg}"
        objdir "obj/WindowsX86/%{cfg.buildcfg}"

    filter { "system:windows", "platforms:x64" }
        removefiles { "src/Linux/**"   }
        files{"src/Windows/x64/*.asm"}
        targetdir "lib/WindowsX64/%{cfg.buildcfg}"
        objdir "obj/WindowsX64/%{cfg.buildcfg}"

    filter { "system:windows", "platforms:arm32" }
        removefiles { "src/Linux/**"   }
        files{"src/Windows/ARM32/*.asm"}
        targetdir "lib/WindowsARM32/%{cfg.buildcfg}"
        objdir "obj/WindowsARM32/%{cfg.buildcfg}"

    filter { "system:windows", "platforms:arm64" }
        removefiles { "src/Linux/**"   }
        files{"src/Windows/ARM64/*.asm"}
        targetdir "lib/WindowsARM64/%{cfg.buildcfg}"
        objdir "obj/WindowsARM64/%{cfg.buildcfg}"
        
    
    filter{}


        
        -- x86 Linux NASM
    filter { "system:linux", "platforms:x86", "files:src/Linux/x86/**.asm" }
        buildcommands {
            "nasm -f elf32 %{file.relpath} -o %{cfg.objdir}/%{file.basename}.o"
        }
        
        buildoutputs {
            "%{cfg.objdir}/%{file.basename}.o"
        }


    -- x64 Linux NASM

    filter { "system:linux", "platforms:x64", "files:src/Linux/x64/**.asm" }
        
        buildcommands {
            "nasm -f elf64 %{file.relpath} -o %{cfg.objdir}/%{file.basename}.o"
        }

        buildoutputs {
            "%{cfg.objdir}/%{file.basename}.o"
        }
        buildmessage "ASM FILE: %{file.relpath}"
        



    -- Linux ARM32 GNU assembler
    filter { "system:linux", "platforms:arm32", "files:src/Linux/ARM32/**.s" }
        buildcommands {
            "arm-linux-gnueabihf-as %{file.relpath} -o %{cfg.objdir}/%{file.basename}.o"
        }

        buildoutputs {
            "%{cfg.objdir}/%{file.basename}.o"
        }


    -- Linux ARM64 GNU assembler
    filter { "system:linux", "platforms:arm64", "files:src/Linux/ARM64/**.s" }
        buildcommands {
            "aarch64-linux-gnu-as %{file.relpath} -o %{cfg.objdir}/%{file.basename}.o"
        }
        
        buildoutputs {
            "%{cfg.objdir}/%{file.basename}.o"
        }


    -- Windows x86 NASM
    filter { "system:windows", "platforms:x86", "files:src/Windows/x86/**.asm" }
        buildcommands {
            "nasm -f win32 %{file.relpath} -o %{cfg.objdir}/%{file.basename}.obj"
        }
        buildoutputs {
            "%{cfg.objdir}/%{file.basename}.obj"
        }



    -- Windows x64 NASM
    filter { "system:windows", "platforms:x64", "files:src/Windows/x64/**.asm" }
        buildcommands {
            "nasm -f win64 %{file.relpath} -o %{cfg.objdir}/%{file.basename}.obj"
        }
        buildoutputs {
            "%{cfg.objdir}/%{file.basename}.obj"
        }



    -- Windows ARM32
    filter { "system:windows", "platforms:arm32", "files:src/Windows/ARM32/**.s" }
        buildcommands {
            "armasm %{file.relpath} -o %{cfg.objdir}/%{file.basename}.obj"
        }
        buildoutputs {
            "%{cfg.objdir}/%{file.basename}.obj"
        }



    -- Windows ARM64
    filter { "system:windows", "platforms:arm64", "files:src/Windows/ARM64/**.s" }
        buildcommands {
            "armasm64 %{file.relpath} -o %{cfg.objdir}/%{file.basename}.obj"
        }
        buildoutputs {
            "%{cfg.objdir}/%{file.basename}.obj"
        }

    filter{}

    
    

    
    

    filter "configurations:Debug"
        defines { "_DEBUG"  , "DEBUG"}
        symbols "On"
        buildoptions {
            "--coverage"
        }

        linkoptions {
            "--coverage"
        }

    filter "configurations:Release"
        defines { "NDEBUG" }
        symbols "On"
        optimize "On"
        buildoptions {
            "--coverage"
        }

        linkoptions {
            "--coverage"
        }

    filter "configurations:Dist"
        defines { "NDEBUG" }
        symbols "Off"
        optimize "On"

    filter {}

group "Tests"

project "FiberJobSystemTests"

    kind "ConsoleApp"
    language "C++"
    
    
    dependson {
        "FiberJobSystem"
    }

    files {
        "tests/**.c",
        "tests/**.cpp"
    }

    libdirs {
        "lib/LinuxX64/%{cfg.buildcfg}"
    }

    includedirs {
        "src",
        "inc"
    }


    links {
        "FiberJobSystem",
        "gtest",
        "gtest_main"
    }


    targetdir "bin/tests/%{cfg.platform}/%{cfg.buildcfg}"
    objdir "obj/tests/%{cfg.platform}/%{cfg.buildcfg}"


    filter "files:**.c"
        cdialect "C17"

    filter "files:**.cpp"
        cppdialect "C++20"


    filter "system:linux"

        includedirs {
            "/usr/include"
        }

        links {
            "pthread"
        }


    filter "system:windows"

        -- change this if you installed gtest somewhere else
        includedirs {
            "C:/Libraries/googletest/include"
        }

        libdirs {
            "C:/Libraries/googletest/lib"
        }


    filter "configurations:Debug"

        defines {
            "_DEBUG",
            "DEBUG"
        }

        symbols "On"

        buildoptions {
            "--coverage"
        }

        linkoptions {
            "--coverage"
        }

    filter "configurations:Release"

        defines {
            "_NDEBUG",
            "NDEBUG"
        }

        symbols "On"
        optimize "On"

        buildoptions {
            "--coverage"
        }

        linkoptions {
            "--coverage"
        }

    filter "configurations:Dist"

        defines {
            "_NDEBUG",
            "NDEBUG"
        }

        symbols "Off"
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
