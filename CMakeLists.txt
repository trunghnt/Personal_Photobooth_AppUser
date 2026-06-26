cmake_minimum_required(VERSION 3.16)

project(Photobooth VERSION 0.1 LANGUAGES C CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# 1. Khai báo thư viện Qt cần thiết (đã có VirtualKeyboard)
find_package(Qt6 REQUIRED COMPONENTS Quick Multimedia Network VirtualKeyboard)

qt_standard_project_setup(REQUIRES 6.8)

# 2. Cấu hình đường dẫn Canon SDK
set(CANON_SDK_BASE "${CMAKE_CURRENT_SOURCE_DIR}/lib/EDSDK/Windows")
set(CANON_INCLUDE_DIR "${CANON_SDK_BASE}/EDSDK/Header")
set(CANON_LIB "${CANON_SDK_BASE}/EDSDK_64/Library/EDSDK.lib")
set(CANON_DLL "${CANON_SDK_BASE}/EDSDK_64/Dll/EDSDK.dll")

if(NOT EXISTS "${CANON_INCLUDE_DIR}/EDSDK.h")
    #message(FATAL_ERROR "KHÔNG TÌM THẤY file EDSDK.h tại: ${CANON_INCLUDE_DIR}")
endif()

if(NOT EXISTS "${CANON_LIB}")
    #message(FATAL_ERROR "KHÔNG TÌM THẤY file EDSDK.lib tại: ${CANON_LIB}")
endif()

# Cấu hình thư viện máy in
set(DNP_ROOT_DIR "${CMAKE_CURRENT_SOURCE_DIR}/lib/Vas High Technology Solution Corporation/Vas High Technology Solution Corporation/Directdll_0.7.1.5")




find_file(DNP_HEADER
    NAMES CspStat.h
    PATHS
    "${DNP_ROOT_DIR}"
    "${DNP_ROOT_DIR}/DLL/64bit"
    "${DNP_ROOT_DIR}/DLL/32bit"
    "${DNP_ROOT_DIR}/include"
    NO_DEFAULT_PATH
)

#if(NOT DNP_HEADER)
##message(FATAL_ERROR "KHÔNG TÌM THẤY CspStat.h – kiểm tra DNP_ROOT_DIR: ${DNP_ROOT_DIR}")
#endif()

get_filename_component(DNP_INCLUDE_DIR "${DNP_HEADER}" DIRECTORY)
#message(STATUS "[DNP SDK] Header: ${DNP_HEADER}")

if(CMAKE_SIZEOF_VOID_P EQUAL 8)
    find_file(DNP_LIB
        NAMES cspstat64.lib
        PATHS
        "${DNP_ROOT_DIR}/DLL/64bit"
        "${DNP_ROOT_DIR}"
        NO_DEFAULT_PATH
    )
else()
    find_file(DNP_LIB
        NAMES cspstat.lib cspstat32.lib
        PATHS
        "${DNP_ROOT_DIR}/DLL/32bit"
        "${DNP_ROOT_DIR}"
        NO_DEFAULT_PATH
    )
endif()
if(NOT DNP_LIB)
    ##message(FATAL_ERROR "KHÔNG TÌM THẤY cspstat64.lib – kiểm tra thư mục DLL/64bit")
endif()
#message(STATUS "[DNP SDK] .lib : ${DNP_LIB}")

if(CMAKE_SIZEOF_VOID_P EQUAL 8)
    find_file(DNP_DLL
        NAMES cspstat64.dll
        PATHS
        "${DNP_ROOT_DIR}/DLL/64bit"
        "${DNP_ROOT_DIR}"
        NO_DEFAULT_PATH
    )
else()
    find_file(DNP_DLL
        NAMES cspstat.dll cspstat32.dll
        PATHS
        "${DNP_ROOT_DIR}/DLL/32bit"
        "${DNP_ROOT_DIR}"
        NO_DEFAULT_PATH
    )
endif()
if(NOT DNP_DLL)
    ##message(FATAL_ERROR "KHÔNG TÌM THẤY cspstat64.dll – kiểm tra thư mục DLL/64bit")
endif()
#message(STATUS "[DNP SDK] .dll : ${DNP_DLL}")

# 3. Khai báo Target Executable và danh sách file C++
qt_add_executable(appPhotobooth
    src/main/main.cpp
    src/camera_control/cameracontrol.h
    src/camera_control/cameracontrol.cpp
    src/time_countdown/timeout.h
    src/time_countdown/timeout.cpp
    src/subjectframeapi/subjectframeapi.h
    src/subjectframeapi/subjectframeapi.cpp
    src/photoslot/photoslotmodel.cpp
    src/photoslot/photoslotmodel.h
    src/system_setting/SystemSettings.cpp
    src/system_setting/SystemSettings.h
    src/vouchermanage/vouchermanage.cpp
    src/vouchermanage/vouchermanage.h
    src/imageprocessor/imageprocessor.cpp
    src/imageprocessor/imageprocessor.h
    src/printer/PrinterSettings.cpp
    src/printer/PrinterSettings.h
)

# 4. Include các thư mục Header cho C++
target_include_directories(appPhotobooth PRIVATE
    ${CANON_INCLUDE_DIR}
    ${DNP_INCLUDE_DIR}
    ${CMAKE_CURRENT_SOURCE_DIR}/src/camera_control
    ${CMAKE_CURRENT_SOURCE_DIR}/src/time_countdown
    ${CMAKE_CURRENT_SOURCE_DIR}/src/subjectframeapi
    ${CMAKE_CURRENT_SOURCE_DIR}/src/photoslot
    ${CMAKE_CURRENT_SOURCE_DIR}/src/system_setting
    ${CMAKE_CURRENT_SOURCE_DIR}/src/vouchermanage
    ${CMAKE_CURRENT_SOURCE_DIR}/src/imageprocessor
    ${CMAKE_CURRENT_SOURCE_DIR}/src/printer
)

# 5. Khai báo Module QML (Đã gom gọn từ khóa QML_FILES và RESOURCES)
qt_add_qml_module(appPhotobooth
    URI Photobooth
    VERSION 1.0
    QML_FILES
    ui/main/Main.qml
    ui/component/AppButton.qml
    ui/component/Clockcountdown.qml
    ui/component/SubjectFrame.qml
    ui/window/CameraSetting.qml
    ui/component/Background.qml
    ui/slotimage/FrameRenderer.qml
    ui/slotimage/ImageDisplay.qml
    ui/slotimage/PhotoSlot.qml
    ui/window/AdminSetting.qml
    ui/window/CustomGroupBox.qml
    ui/window/EventSettings.qml
    ui/window/LocalDBMonitor.qml
    ui/window/NetworkDiagnostics.qml
    ui/window/PaymentSettings.qml
    ui/window/PrinterSettings.qml
    ui/window/SystemSettings.qml
    ui/window/VoucherUI.qml
    ui/component/WaitingConnect.qml
    RESOURCES
    assets/images/image_4cut.png
    assets/images/image_6cut.png
    assets/images/image_multicut.png
    assets/images/image_sub2_9cut.gif
    assets/images/image_logo.png
    assets/images/frame_cat.png
    assets/videos/video_startbackground.mp4
    assets/videos/video_normalbackground.mp4
    assets/images/Cat_Background.png
    assets/images/Cat_Item.png
    assets/images/Cat_Subject.png
)

set_target_properties(appPhotobooth PROPERTIES
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE TRUE
    # Bỏ comment dòng dưới nếu muốn ẩn cửa sổ Console (cmd) khi chạy App trên Windows
    # WIN32_EXECUTABLE TRUE
)

# 6. Liên kết thư viện (Gom chung các PRIVATE cho gọn)
target_link_libraries(appPhotobooth
    PRIVATE
    Qt6::Quick
    Qt6::Multimedia
    Qt6::Network
    Qt6::VirtualKeyboard
    "${CANON_LIB}"
    "${DNP_LIB}"
)

include(GNUInstallDirs)
install(TARGETS appPhotobooth
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)

# 7. Copy file dll của Canon vào thư mục Build để chạy không bị lỗi thiếu dll
file(GLOB_RECURSE ALL_EXTERNAL_DLLS "${CMAKE_CURRENT_SOURCE_DIR}/lib/*.dll")


foreach(DLL_PATH ${ALL_EXTERNAL_DLLS})
    # Trích xuất tên file (ví dụ: EDSDK.dll hoặc cspstat64.dll) để hiển thị thông báo
    get_filename_component(DLL_NAME "${DLL_PATH}" NAME)

    # Tạo lệnh copy sau khi build xong target appPhotobooth
    add_custom_command(TARGET appPhotobooth POST_BUILD
        COMMAND ${CMAKE_COMMAND} -E copy_if_different
            "${DLL_PATH}"
            $<TARGET_FILE_DIR:appPhotobooth>
        COMMENT "Auto-copying external dependency: ${DLL_NAME}"
    )
endforeach()

install(TARGETS appPhotobooth
    BUNDLE  DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
