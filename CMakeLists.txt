cmake_minimum_required(VERSION 3.20)
project(mock-services-demo CXX)

# === Output directories ===
set(CMAKE_RUNTIME_OUTPUT_DIRECTORY "${CMAKE_SOURCE_DIR}/bin")

# === C++ Standard ===
set(CMAKE_CXX_STANDARD 11)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# === Threads (needed by mock-services static library) ===
find_package(Threads REQUIRED)

# === Paths to bundled libraries ===
set(MOCK_DIR    "${CMAKE_SOURCE_DIR}/lib/mock-services")
set(MOCK_LIB    "${MOCK_DIR}/lib/libmock-services.a")
set(PUGIXML_LIB "${MOCK_DIR}/lib/libpugixml.a")
set(LIBSSH_LIB  "${MOCK_DIR}/lib/libssh.a")
set(MBEDTLS_DIR "${MOCK_DIR}/lib")
set(MOCK_INCLUDE  "${MOCK_DIR}/include")

# === Import bundled static libraries ===

# mock-services (depende de: pugixml, libssh, pthread)
add_library(mock-services::mock-services STATIC IMPORTED GLOBAL)
set_target_properties(mock-services::mock-services PROPERTIES
    IMPORTED_LOCATION              "${MOCK_LIB}"
    INTERFACE_INCLUDE_DIRECTORIES  "${MOCK_INCLUDE}"
    INTERFACE_LINK_LIBRARIES       "Threads::Threads;pugixml::pugixml;libssh::libssh"
)

# pugixml
add_library(pugixml::pugixml STATIC IMPORTED GLOBAL)
set_target_properties(pugixml::pugixml PROPERTIES
    IMPORTED_LOCATION "${PUGIXML_LIB}"
)

# libssh (depende de: mbedtls, mbedx509, mbedcrypto)
add_library(libssh::libssh STATIC IMPORTED GLOBAL)
set_target_properties(libssh::libssh PROPERTIES
    IMPORTED_LOCATION "${LIBSSH_LIB}"
    INTERFACE_LINK_LIBRARIES "mbedtls::mbedtls;mbedx509::mbedx509;mbedcrypto::mbedcrypto"
)

# mbedtls (depende de: mbedcrypto)
add_library(mbedtls::mbedtls STATIC IMPORTED GLOBAL)
set_target_properties(mbedtls::mbedtls PROPERTIES
    IMPORTED_LOCATION "${MBEDTLS_DIR}/libmbedtls.a"
    INTERFACE_LINK_LIBRARIES "mbedx509::mbedx509;mbedcrypto::mbedcrypto"
)

# mbedx509 (depende de: mbedcrypto)
add_library(mbedx509::mbedx509 STATIC IMPORTED GLOBAL)
set_target_properties(mbedx509::mbedx509 PROPERTIES
    IMPORTED_LOCATION "${MBEDTLS_DIR}/libmbedx509.a"
    INTERFACE_LINK_LIBRARIES "mbedcrypto::mbedcrypto"
)

# mbedcrypto
add_library(mbedcrypto::mbedcrypto STATIC IMPORTED GLOBAL)
set_target_properties(mbedcrypto::mbedcrypto PROPERTIES
    IMPORTED_LOCATION "${MBEDTLS_DIR}/libmbedcrypto.a"
    INTERFACE_LINK_LIBRARIES "${MBEDTLS_DIR}/libeverest.a;${MBEDTLS_DIR}/libp256m.a"
)

# === Option for SFTP ===
option(MOCK_SERVICES_ENABLE_SFTP "Build the SFTP example" ON)

# === Helper function ===
function(add_mock_example NAME SOURCE)
    add_executable(${NAME} "${SOURCE}")
    target_link_libraries(${NAME} PRIVATE mock-services::mock-services)
    target_include_directories(${NAME} PRIVATE "${MOCK_INCLUDE}/httplib")
    target_link_options(${NAME} PRIVATE -s)
endfunction()

# === Examples ===
add_mock_example(rest_example rest_example.cpp)
add_mock_example(soap_example soap_example.cpp)
add_mock_example(ftp_example  ftp_example.cpp)
add_mock_example(mqtt_example mqtt_example.cpp)

if(MOCK_SERVICES_ENABLE_SFTP)
    add_mock_example(sftp_example sftp_example.cpp)
endif()
