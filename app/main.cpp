#include <filesystem>
#include <iterator>
#include <string>
#ifdef _WIN32
#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#include <shellapi.h>
#else
#include <cstdlib>
#include <iostream>
#endif

namespace fs = std::filesystem;

static fs::path executablePath(
#ifdef _WIN32
    HINSTANCE instance
#else
    const char* argv0
#endif
) {
#ifdef _WIN32
    wchar_t buffer[32768]{};
    const DWORD length = GetModuleFileNameW(instance, buffer, static_cast<DWORD>(std::size(buffer)));
    return length ? fs::path(std::wstring(buffer, length)) : fs::current_path() / "BTVG-Core.exe";
#else
    std::error_code ec;
    auto path = fs::canonical(argv0, ec);
    return ec ? fs::absolute(argv0) : path;
#endif
}

static int launchDashboard(const fs::path& executable) {
    const fs::path page = executable.parent_path() / "assets" / "index.html";
    if (!fs::exists(page)) {
#ifdef _WIN32
        MessageBoxW(nullptr, L"BTVG:Core dashboard files are missing. Keep the assets folder beside the application.",
                    L"BTVG:Core", MB_OK | MB_ICONERROR);
#else
        std::cerr << "BTVG:Core dashboard files are missing: " << page << "\n";
#endif
        return 1;
    }

#ifdef _WIN32
    const auto result = reinterpret_cast<INT_PTR>(
        ShellExecuteW(nullptr, L"open", page.c_str(), nullptr, nullptr, SW_SHOWNORMAL));
    return result > 32 ? 0 : 1;
#elif defined(__APPLE__)
    const std::string command = "open " + std::string("\"") + page.string() + "\"";
    return std::system(command.c_str());
#else
    const std::string command = "xdg-open " + std::string("\"") + page.string() + "\"";
    return std::system(command.c_str());
#endif
}

#ifdef _WIN32
int WINAPI wWinMain(HINSTANCE instance, HINSTANCE, PWSTR, int) {
    return launchDashboard(executablePath(instance));
}
#else
int main(int argc, char** argv) {
    if (argc < 1) return 1;
    return launchDashboard(executablePath(argv[0]));
}
#endif
