
project "FiberJobSystem"
    kind "SharedLib"
    language "C++"
    

    includedirs { "src" , "inc" , "../EngineSDKTools/inc"}
    cleancommands {
        "{RMDIR} %{prj.location}/lib",
        "{RMDIR} %{prj.location}/obj",
        "{RMDIR} %{prj.location}/bin",
        "{RMDIR} %{prj.location}/reports"
    }

    
    files{
        "./src/**.c",
        "./src/**.cpp",
        "./src/*.c",
        "./src/*.cpp"
        
    }

    -- C files use C17
    filter "files:**.c"
        cdialect "C17"

    -- C++ files use C++20
    filter "files:**.cpp"
        cppdialect "C++20"

    filter{}

        


    filter {"system:linux"}
        removefiles { "src/Windows/**" , "src/**/Windows/**"  }
        targetdir "lib/Linux/%{cfg.platform}/%{cfg.buildcfg}"
        objdir "obj/Linux/%{cfg.platform}/%{cfg.buildcfg}"
        buildoptions{
            "-fvisibility=hidden"
        }
        defines{
            "_SDK_LINUX" ,
            "_SDK_BUILD"
        }

    filter {"system:windows"}
        removefiles { "src/Linux/**" , "src/**/Linux/**"  }
        targetdir "lib/Windows/%{cfg.platform}/%{cfg.buildcfg}"
        objdir "obj/Windows/%{cfg.platform}/%{cfg.buildcfg}"
        defines{
            "_SDK_WINDOWS" ,
            "_SDK_BUILD"
        }
    filter{}





    filter { "system:linux", "platforms:x86" }
        files{"src/Linux/x86/*.asm" , "src/**/Linux/x86/*.asm"}

    filter { "system:linux", "platforms:x64" }
        files{"src/Linux/x64/*.asm" , "src/**/Linux/x64/*.asm"}

    filter { "system:linux", "platforms:arm32" }
        files{"src/Linux/ARM32/*.s" , "src/**/Linux/ARM32/*.s"}

    filter { "system:linux", "platforms:arm64" }
        files{"src/Linux/ARM64/*.s" , "src/**/Linux/ARM64/*.s"}

    filter{}






    filter { "system:windows", "platforms:x86" }
        files{"src/Windows/x86/*.asm" , "src/**/Windows/x86/*.asm"}

    filter { "system:windows", "platforms:x64" }
        files{"src/Windows/x64/*.asm" , "src/**/Windows/x64/*.asm"}

    filter { "system:windows", "platforms:arm32" }
        files{"src/Windows/ARM32/*.asm" , "src/**/Windows/ARM32/*.asm"}

    filter { "system:windows", "platforms:arm64" }
        files{"src/Windows/ARM64/*.asm" , "src/**/Windows/ARM64/*.asm"}
        
    
    filter{}


        
        -- x86 Linux NASM
    filter { "system:linux", "platforms:x86", "files:src/**/*.asm" }
        buildcommands {
            "nasm -f elf32 %{file.relpath} -o %{cfg.objdir}/%{file.basename}.o"
        }
        
        buildoutputs {
            "%{cfg.objdir}/%{file.basename}.o"
        }


    -- x64 Linux NASM
    filter { "system:linux", "platforms:x64", "files:src/**/*.asm" }
        
        buildcommands {
            "nasm -f elf64 %{file.relpath} -o %{cfg.objdir}/%{file.basename}.o"
        }

        buildoutputs {
            "%{cfg.objdir}/%{file.basename}.o"
        }
        
        



    -- Linux ARM32 GNU assembler
    filter { "system:linux", "platforms:arm32", "files:src/**/*.s" }
        buildcommands {
            "arm-linux-gnueabihf-as %{file.relpath} -o %{cfg.objdir}/%{file.basename}.o"
        }

        buildoutputs {
            "%{cfg.objdir}/%{file.basename}.o"
        }


    -- Linux ARM64 GNU assembler
    filter { "system:linux", "platforms:arm64", "files:src/**/*.s" }
        buildcommands {
            "aarch64-linux-gnu-as %{file.relpath} -o %{cfg.objdir}/%{file.basename}.o"
        }
        
        buildoutputs {
            "%{cfg.objdir}/%{file.basename}.o"
        }


    -- Windows x86 NASM
    filter { "system:windows", "platforms:x86", "files:src/**/*.asm" }
        buildcommands {
            "nasm -f win32 %{file.relpath} -o %{cfg.objdir}/%{file.basename}.obj"
        }
        buildoutputs {
            "%{cfg.objdir}/%{file.basename}.obj"
        }



    -- Windows x64 NASM
    filter { "system:windows", "platforms:x64", "files:src/**/*.asm" }
        buildcommands {
            "nasm -f win64 %{file.relpath} -o %{cfg.objdir}/%{file.basename}.obj"
        }
        buildoutputs {
            "%{cfg.objdir}/%{file.basename}.obj"
        }



    -- Windows ARM32
    filter { "system:windows", "platforms:arm32", "files:src/**/*.asm" }
        buildcommands {
            "armasm %{file.relpath} -o %{cfg.objdir}/%{file.basename}.obj"
        }
        buildoutputs {
            "%{cfg.objdir}/%{file.basename}.obj"
        }



    -- Windows ARM64
    filter { "system:windows", "platforms:arm64", "files:src/**/*.asm" }
        buildcommands {
            "armasm64 %{file.relpath} -o %{cfg.objdir}/%{file.basename}.obj"
        }
        buildoutputs {
            "%{cfg.objdir}/%{file.basename}.obj"
        }

    filter{}

    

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

    

    includedirs {
        "src",
        "inc",
        "../EngineSDKTools/inc"
    }


    links {
        "FiberJobSystem",
        "gtest",
        "gtest_main"
    }

    filter{ "system:linux"}
        targetdir "bin/tests/Linux/%{cfg.platform}/%{cfg.buildcfg}"
        objdir "obj/tests/Linux/%{cfg.platform}/%{cfg.buildcfg}"
        buildoptions{
            "-fvisibility=hidden"
        }
        includedirs {
            "/usr/include"
        }

        links {
            "pthread"
        }
        defines{
            "_SDK_LINUX"
        }

    filter{ "system:windows"}
        targetdir "bin/tests/Windows/%{cfg.platform}/%{cfg.buildcfg}"
        objdir "obj/tests/Windows/%{cfg.platform}/%{cfg.buildcfg}"
        -- change this if you installed gtest somewhere else
        includedirs {
            "C:/Libraries/googletest/include"
        }

        libdirs {
            "C:/Libraries/googletest/lib"
        }
        defines{
            "_SDK_WINDOWS"
        }
    filter{}

    filter "files:**.c"
        cdialect "C17"

    filter "files:**.cpp"
        cppdialect "C++20"

    filter {}

    filter {"system:linux" , "platforms:x86" }
        buildoptions {
            "-m32"
        }

        linkoptions {
            "-m32"
        }
        libdirs {
            "lib/Linux/x86/%{cfg.buildcfg}"
        }

    filter {"system:linux" , "platforms:x64" }
        libdirs {
            "lib/Linux/x64/%{cfg.buildcfg}"
        }

    filter {"system:linux" , "platforms:arm32" }
        libdirs {
            "lib/Linux/ARM32/%{cfg.buildcfg}"
        }

    filter {"system:linux" , "platforms:arm64" }
        libdirs {
            "lib/Linux/ARM64/%{cfg.buildcfg}"
        }

    filter {}

    filter {"system:windows" , "platforms:x86" }
        
        libdirs {
            "lib/Windows/x86/%{cfg.buildcfg}"
        }

    filter {"system:windows" , "platforms:x64" }
        libdirs {
            "lib/Windows/x64/%{cfg.buildcfg}"
        }

    filter {"system:windows" , "platforms:arm32" }
        libdirs {
            "lib/Windows/ARM32/%{cfg.buildcfg}"
        }

    filter {"system:windows" , "platforms:arm64" }
        libdirs {
            "lib/Windows/ARM64/%{cfg.buildcfg}"
        }

    filter{}

    
    
filter {}




group "BenchMarks"

project "FiberJobSystemPerformance"

    kind "ConsoleApp"
    language "C++"

    

    dependson {
        "FiberJobSystem"
    }

    files {
        "performance/**/*.cpp",
        "performance/*.cpp",
        "performance/**/*.c",
        "performance/*.c"
    }

    includedirs {
        "src",
        "inc",
        "../EngineSDKTools/inc"
    }

    links {
        "FiberJobSystem",
        "benchmark"
    }

    filter "files:**.c"
        cdialect "C17"

    filter "files:**.cpp"
        cppdialect "C++20"
    filter {}

    filter{ "system:linux"}
        targetdir "bin/perf/Linux/%{cfg.platform}/%{cfg.buildcfg}"
        objdir "obj/perf/Linux/%{cfg.platform}/%{cfg.buildcfg}"
        libdirs {
            "lib/Linux/%{cfg.platform}/%{cfg.buildcfg}"
        }
        links {
            "pthread"
        }
        buildoptions{
            "-fvisibility=hidden"
        }

    filter{ "system:windows"}
        targetdir "bin/perf/Windows/%{cfg.platform}/%{cfg.buildcfg}"
        objdir "obj/perf/Windows/%{cfg.platform}/%{cfg.buildcfg}"
        libdirs {
            "lib/Windows/%{cfg.platform}/%{cfg.buildcfg}"
        }

  

        


    filter {}
