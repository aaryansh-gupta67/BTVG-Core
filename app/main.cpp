#ifdef _WIN32
#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#include <string>

namespace {
constexpr COLORREF BG = RGB(10, 18, 34);
constexpr COLORREF PANEL = RGB(20, 35, 58);
constexpr COLORREF CYAN = RGB(55, 194, 255);
constexpr COLORREF WHITE = RGB(238, 245, 255);
constexpr COLORREF MUTED = RGB(155, 176, 202);

const wchar_t* modules[] = {
    L"BTVG:Studio", L"BTVG:Editor", L"BTVG:Projects", L"BTVG:Builder",
    L"BTVG:Compiler", L"BTVG:Debugger", L"BTVG:Terminal", L"BTVG:Designer",
    L"BTVG:Database", L"BTVG:AI", L"BTVG:Extensions", L"BTVG:Packages",
    L"BTVG:Git", L"BTVG:Cloud", L"BTVG:Simulator", L"BTVG:Device Manager",
    L"BTVG:Firmware", L"BTVG:MicroPython", L"BTVG:Arduino", L"BTVG:Web",
    L"BTVG:Mobile", L"BTVG:Desktop", L"BTVG:Game Studio", L"BTVG:Docs",
    L"BTVG:Settings", L"BTVG:Updater", L"BTVG:Testing", L"BTVG:Deployment"
};

void text(HDC dc, int x, int y, const wchar_t* value, COLORREF color, int size, bool bold = false) {
    SetTextColor(dc, color);
    SetBkMode(dc, TRANSPARENT);
    HFONT font = CreateFontW(-size, 0, 0, 0, bold ? FW_BOLD : FW_NORMAL,
                             FALSE, FALSE, FALSE, DEFAULT_CHARSET,
                             OUT_DEFAULT_PRECIS, CLIP_DEFAULT_PRECIS,
                             CLEARTYPE_QUALITY, DEFAULT_PITCH, L"Segoe UI");
    HGDIOBJ old = SelectObject(dc, font);
    TextOutW(dc, x, y, value, static_cast<int>(wcslen(value)));
    SelectObject(dc, old);
    DeleteObject(font);
}

void panel(HDC dc, RECT r, COLORREF color) {
    HBRUSH brush = CreateSolidBrush(color);
    HPEN pen = CreatePen(PS_SOLID, 1, RGB(39, 62, 91));
    HGDIOBJ oldBrush = SelectObject(dc, brush);
    HGDIOBJ oldPen = SelectObject(dc, pen);
    RoundRect(dc, r.left, r.top, r.right, r.bottom, 12, 12);
    SelectObject(dc, oldBrush);
    SelectObject(dc, oldPen);
    DeleteObject(brush);
    DeleteObject(pen);
}

LRESULT CALLBACK WindowProc(HWND hwnd, UINT msg, WPARAM wp, LPARAM lp) {
    switch (msg) {
    case WM_PAINT: {
        PAINTSTRUCT ps{};
        HDC dc = BeginPaint(hwnd, &ps);
        RECT client{};
        GetClientRect(hwnd, &client);
        HBRUSH bg = CreateSolidBrush(BG);
        FillRect(dc, &client, bg);
        DeleteObject(bg);

        text(dc, 28, 22, L"BTVG:Core", CYAN, 30, true);
        text(dc, 30, 62, L"Unified Development Platform", MUTED, 15);
        RECT badge{client.right - 126, 28, client.right - 26, 62};
        panel(dc, badge, RGB(19, 65, 75));
        text(dc, badge.left + 18, 37, L"TRIAL 1.0", CYAN, 13, true);

        text(dc, 30, 112, L"Your workspace", WHITE, 21, true);
        text(dc, 30, 144, L"Choose a module to begin. More features will be enabled during trial development.",
             MUTED, 13);

        const int left = 30, top = 184, gapX = 12, gapY = 12;
        const int cols = 4, cardW = (client.right - 60 - gapX * (cols - 1)) / cols;
        const int cardH = 68;
        for (int i = 0; i < 28; ++i) {
            int col = i % cols;
            int row = i / cols;
            int x = left + col * (cardW + gapX);
            int y = top + row * (cardH + gapY);
            RECT r{x, y, x + cardW, y + cardH};
            panel(dc, r, PANEL);
            wchar_t number[8]{};
            wsprintfW(number, L"%02d", i + 1);
            text(dc, x + 12, y + 11, number, CYAN, 12, true);
            text(dc, x + 43, y + 10, modules[i], WHITE, 14, true);
            text(dc, x + 43, y + 35, L"Trial module", MUTED, 11);
        }

        RECT status{30, client.bottom - 56, client.right - 30, client.bottom - 20};
        panel(dc, status, RGB(15, 29, 48));
        text(dc, 45, status.top + 10, L"Workspace ready", CYAN, 12, true);
        text(dc, 190, status.top + 10, L"No device connection is assumed. Hardware status will require verified communication.",
             MUTED, 11);
        EndPaint(hwnd, &ps);
        return 0;
    }
    case WM_ERASEBKGND:
        return 1;
    case WM_DESTROY:
        PostQuitMessage(0);
        return 0;
    default:
        return DefWindowProcW(hwnd, msg, wp, lp);
    }
}
}

int WINAPI wWinMain(HINSTANCE instance, HINSTANCE, PWSTR, int show) {
    const wchar_t CLASS_NAME[] = L"BTVGCoreTrialWindow";
    WNDCLASSW wc{};
    wc.lpfnWndProc = WindowProc;
    wc.hInstance = instance;
    wc.lpszClassName = CLASS_NAME;
    wc.hCursor = LoadCursorW(nullptr, IDC_ARROW);
    wc.hbrBackground = nullptr;
    if (!RegisterClassW(&wc)) return 1;

    HWND hwnd = CreateWindowExW(0, CLASS_NAME, L"BTVG:Core — Trial 1.0",
        WS_OVERLAPPEDWINDOW, CW_USEDEFAULT, CW_USEDEFAULT, 1120, 760,
        nullptr, nullptr, instance, nullptr);
    if (!hwnd) return 1;
    ShowWindow(hwnd, show);
    UpdateWindow(hwnd);

    MSG msg{};
    while (GetMessageW(&msg, nullptr, 0, 0) > 0) {
        TranslateMessage(&msg);
        DispatchMessageW(&msg);
    }
    return static_cast<int>(msg.wParam);
}
#else
#include <iostream>
int main() {
    std::cout << "BTVG:Core Trial 1.0 - native Windows GUI target.\n";
    std::cout << "Build this target on Windows to launch the desktop interface.\n";
    return 0;
}
#endif
