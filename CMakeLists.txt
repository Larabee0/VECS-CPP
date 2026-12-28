cmake_minimum_required (VERSION 3.28)

set (TEMPLATE_NAME "VECS-CPP")

list(APPEND CMAKE_MODULE_PATH "${CMAKE_CURRENT_SOURCE_DIR}/CMake")
project (${TEMPLATE_NAME})
find_package(glm REQUIRED) # instead of system.numerics
find_package(Vulkan REQUIRED) # vulkan hpp bindings
find_package(SDL3 REQUIRED) # sdl bindings
find_package(meshoptimizer REQUIRED) # mesh optimizer bindings
find_package(tinygltf REQUIRED) # instead of assimp
find_package(vma REQUIRED) # vulkan memory allocator bindings
find_package(slang REQUIRED) # slang compiler instead of shaderc
# image importer & BCn compressor https://github.com/KhronosGroup/KTX-Software
# jolt physics https://github.com/jrouwe/JoltPhysics.git
# mikktspace tangent generator https://github.com/mmikk/MikkTSpace.git
# noesis gui

set(TEMPLATE_DIR ${CMAKE_BINARY_DIR}/${TEMPLATE_NAME})

add_executable (${TEMPLATE_NAME} main.cpp)

set_target_properties (${TEMPLATE_NAME} PROPERTIES RUNTIME_OUTPUT_DIRECTORY ${TEMPLATE_DIR})
set_target_properties (${TEMPLATE_NAME} PROPERTIES CXX_STANDARD 20)

target_include_directories(${TEMPLATE_NAME} PUBLIC ${SDL3_INCLUDE_DIRS})
target_include_directories(${TEMPLATE_NAME} PUBLIC ${meshoptimizer_SOURCE_DIR})
target_include_directories(${TEMPLATE_NAME} PUBLIC ${slang_INCLUDE_DIR})

target_compile_definitions(${TEMPLATE_NAME} PRIVATE SDL_MAIN_USE_CALLBACKS)

target_link_libraries(${TEMPLATE_NAME} ${slang_LIBRARIES} ${Vulkan_LIBRARIES} SDL3::SDL3 meshoptimizer tinygltf::tinygltf) # vma::vma glm::glm


if(WIN32)
  if(${CMAKE_GENERATOR} MATCHES "Visual Studio.*")
    set_target_properties(${TEMPLATE_NAME} PROPERTIES VS_DEBUGGER_WORKING_DIRECTORY ${TEMPLATE_DIR})
  endif()
endif()